# frozen_string_literal: true

require "fileutils"
require "memory_project"
require "stringio"
require "test_helper"
require "timeout"
require "tmpdir"

# What a person who runs alibi sees for each fault of the kdl gem that once hung Alibi or crashed it with a backtrace: a
# line on standard error that names the alibi file, and exit status 2, as for any other mistake in it.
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

  # The reader's time limit is five seconds, so the test gives it a short one. Everything else is the real reader.
  def test_a_block_comment_with_no_end_is_a_one_line_error_that_names_the_time_limit
    File.write(File.join(@folder, "bad.kdl"), "#{HEAD}/* x\n")

    assert_equal(2, with_limit(0.05) { run_with("bad.kdl") })
    assert_equal(
      "alibi: bad.kdl: reading the alibi file as KDL took longer than 0.05 seconds, so Alibi gave up\n",
      @err.string
    )
  end

  def test_a_string_that_a_backslash_ends_the_text_in_is_a_one_line_error
    assert_one_line_error(%(files "lib/**/*.rb"\npattern "TODO\\), "the text ends in the middle of a string (2:15)")
  end

  def test_a_space_or_a_comment_after_a_closing_brace_is_read
    File.write(
      File.join(@folder, "todos.kdl"),
      "#{HEAD}alibi \"lib/a.rb\" {\n  snippet \"x\"\n  reason \"y\"\n} // z\n"
    )

    assert_equal(1, run_with("todos.kdl"))
    assert_empty(@err.string)
  end

  private def assert_one_line_error(text, message)
    File.write(File.join(@folder, "bad.kdl"), text)

    assert_equal(2, Timeout.timeout(5) { run_with("bad.kdl") })
    assert_equal("alibi: bad.kdl: #{message}\n", @err.string)
  end

  private def with_limit(limit)
    reader = Alibi::AlibiFile::KdlReader
    original = reader.method(:new)
    reader.define_singleton_method(:new) { |source, **| original.call(source, limit:) }
    yield
  ensure
    reader.singleton_class.remove_method(:new)
  end

  private def run_with(*arguments)
    projects = MemoryProject.new(["lib/a.rb", "done\n"])
    Alibi::CommandLine.new(out: @out, err: @err, folder: @folder, projects:).run(arguments)
  end
end
