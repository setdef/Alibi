# frozen_string_literal: true

require "alibi_ids"
require "fileutils"
require "memory_project"
require "sealed_text"
require "stringio"
require "test_helper"
require "tmpdir"

# What a person who runs alibi sees for each fault of the kdl gem, 2.2.0, that once hung Alibi, crashed it with a
# backtrace, or refused KDL 2: a line on standard error that names the alibi file, and exit status 2, for the first two,
# which ferro-kdl reads as the mistakes they are; and no error for a space or a comment after a closing brace.
# No time limit wraps a run: ferro-kdl's parse is native code, which Ruby's Timeout can't interrupt, so a parse that
# hung again would hang the test until the build's own time limit ended it.
class CommandLineKdlFaultsTest < Minitest::Test
  HEAD = %(files "lib/**/*.rb"\npattern "TODO"\n)
  private_constant(:HEAD)

  def setup
    @out = StringIO.new
    @err = StringIO.new
    @folder = Dir.mktmpdir("alibi-kdl-faults-")
  end

  def teardown
    FileUtils.remove_entry(@folder)
  end

  def test_a_block_comment_with_no_end_is_a_one_line_error_that_says_where_it_is
    assert_one_line_error("#{HEAD}/* x\n", "Expected closing of multi-line comment (1:1)")
  end

  def test_a_string_that_a_backslash_ends_the_text_in_is_a_one_line_error
    assert_one_line_error(%(files "lib/**/*.rb"\npattern "TODO\\), "Expected quoted string (2:9)")
  end

  def test_a_syntax_error_says_its_line_and_its_column_in_characters
    assert_one_line_error(
      %(files "lib/**/*.rb"\né "TODO" 1.\n),
      "Non-digit character found after the '.' of a float (2:10)"
    )
  end

  def test_a_comment_after_a_closing_brace_is_read
    id = AlibiIds.id("TODO", path: "lib/a.rb")
    others = %(  tried "t"\n  evidence "e"\n  unfixable "u"\n  reason "y"\n)
    alibi = %(alibi "lib/a.rb" {\n  id "#{id}"\n  snippet "TODO"\n#{others}} // z\n)
    File.binwrite(File.join(@folder, "ok.kdl"), SealedText.nodes("#{HEAD}#{alibi}"))

    assert_equal(0, run_with("ok.kdl"))
    assert_equal(["ok.kdl: passed: 1 match in 1 file, each with its alibi\n", ""], [@out.string, @err.string])
  end

  private def assert_one_line_error(text, message)
    File.binwrite(File.join(@folder, "bad.kdl"), text)

    assert_equal(2, run_with("bad.kdl"))
    assert_equal("alibi: bad.kdl: #{message}\n", @err.string)
  end

  private def run_with(*arguments)
    projects = MemoryProject.new(["lib/a.rb", "TODO\n"])
    Alibi::CommandLine.new(out: @out, err: @err, folder: @folder, project: projects).run(arguments)
  end
end
