# frozen_string_literal: true

require "fileutils"
require "memory_project"
require "sealed_text"
require "stringio"
require "test_helper"
require "tmpdir"

# The verdicts on the alibi files of a command line, one for each file that could be read.
class VerdictsTest < Minitest::Test
  TODOS = SealedText.of(%(files "lib/**/*.rb"\npattern "TODO"\n))
  FIXMES = SealedText.of(%(files "lib/**/*.rb"\npattern "FIXME"\n))
  private_constant(:TODOS, :FIXMES)

  def setup
    @err = StringIO.new
    @folder = Dir.mktmpdir("alibi-verdicts-")
    @projects = MemoryProject.new(["lib/a.rb", "x = 1 # FIXME\n"])
  end

  def teardown
    FileUtils.remove_entry(@folder)
  end

  def test_gives_the_name_and_the_verdict_of_each_alibi_file_in_order
    write(["a.kdl", TODOS], ["b.kdl", FIXMES])

    verdicts = verdicts_of("a.kdl", "b.kdl").to_a

    assert_equal(%w[a.kdl b.kdl], verdicts.map(&:first))
    assert_equal([true, false], verdicts.map { |_name, verdict| verdict.passed? })
    assert_empty(@err.string)
  end

  def test_gives_no_verdict_for_an_alibi_file_that_cant_be_read_and_writes_its_error_line
    write(["a.kdl", TODOS], ["c.kdl", FIXMES])

    names = verdicts_of("a.kdl", "missing.kdl", "c.kdl").map(&:first)

    assert_equal(%w[a.kdl c.kdl], names)
    assert_match(/\Aalibi: missing\.kdl: /, @err.string)
  end

  def test_checks_an_alibi_file_only_when_its_verdict_is_asked_for
    write(["a.kdl", TODOS], ["b.kdl", FIXMES])

    verdicts_of("a.kdl", "b.kdl").first

    assert_equal(1, @projects.folders.size)
  end

  def test_looks_for_the_project_from_the_folder_of_each_alibi_file
    write(["sub/a.kdl", TODOS])

    verdicts_of("sub/a.kdl").to_a

    assert_equal([File.join(@folder, "sub")], @projects.folders)
  end

  def test_is_a_collection_of_the_verdicts_it_gives
    write(["a.kdl", TODOS])

    assert_equal(1, verdicts_of("a.kdl").count)
  end

  private def write(*files)
    files.each do |path, text|
      FileUtils.mkdir_p(File.dirname(File.join(@folder, path)))
      File.write(File.join(@folder, path), text)
    end
  end

  private def verdicts_of(*names)
    files = Alibi::AlibiFiles.new(names, folder: @folder, err: @err)
    Alibi::Verdicts.new(files, projects: @projects)
  end
end
