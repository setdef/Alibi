# frozen_string_literal: true

require "fileutils"
require "memory_project"
require "sealed_text"
require "stringio"
require "test_helper"
require "tmpdir"

# What a check, a list, and each command that reads an alibi file say to an alibi file with no `format` node, which
# someone wrote by hand: one line on standard error with the commands that create it anew, and exit status 2.
class CommandLineHandWrittenTest < Minitest::Test
  include(SealedText)

  HAND = %(files "lib/**/*.rb"\npattern "TODO"\n)
  LINE = "alibi: hand.kdl: was written by hand, and Alibi reads only an alibi file that it wrote and sealed: " \
    "move it aside, run alibi init hand.kdl " \
    "--files=GLOB --pattern=REGEX with its glob and pattern, then run alibi add hand.kdl, which walks each match\n"
  private_constant(:HAND, :LINE)

  def setup
    @out = StringIO.new
    @err = StringIO.new
    @folder = Dir.mktmpdir("alibi-command-line-hand-written-")
    File.write(File.join(@folder, "hand.kdl"), HAND)
  end

  def teardown
    FileUtils.remove_entry(@folder)
  end

  def test_a_check_refuses_it_with_exit_status_2_and_checks_no_project_for_it
    assert_equal(2, run_with("hand.kdl"))
    assert_equal(LINE, @err.string)
    assert_empty(@out.string)
  end

  def test_a_check_of_the_alibi_folder_refuses_it_by_the_name_it_found
    FileUtils.mkdir_p(File.join(@folder, ".config/alibi"))
    File.write(File.join(@folder, ".config/alibi/hand.kdl"), HAND)

    assert_equal(2, run_with)
    assert_equal(LINE.gsub("hand.kdl", ".config/alibi/hand.kdl"), @err.string)
  end

  def test_a_check_still_checks_the_alibi_files_that_alibi_wrote_and_the_error_outweighs_them
    File.write(File.join(@folder, "todos.kdl"), sealed(HAND))

    assert_equal(2, run_with("hand.kdl", "todos.kdl"))
    assert_equal(LINE, @err.string)
    assert_equal("todos.kdl: passed: no matches in 1 file\n", @out.string)
  end

  def test_a_list_refuses_it_the_same_way_and_lists_nothing
    assert_equal(2, run_with("list", "hand.kdl"))
    assert_equal(LINE, @err.string)
    assert_empty(@out.string)
  end

  def test_a_list_of_the_others_goes_on
    alibi = %(alibi "lib/a.rb" {\nsnippet "done"\nreason "Why."\n}\n)
    File.write(File.join(@folder, "todos.kdl"), sealed("#{HAND}#{alibi}"))

    assert_equal(2, run_with("list", "hand.kdl", "todos.kdl"))
    assert_equal(LINE, @err.string)
    assert_match(%r{\Aalibi \h{7} lib/a\.rb\n  done\n}, @out.string)
  end

  def test_a_list_by_id_refuses_it_the_same_way
    assert_equal(2, run_with("list", "hand.kdl", "--id", "0a916d4"))
    assert_equal(LINE, @err.string)
  end

  private def run_with(*arguments)
    projects = MemoryProject.new(["lib/a.rb", "done\n"])
    Alibi::CommandLine.new(out: @out, err: @err, folder: @folder, project: projects).run(arguments)
  end
end
