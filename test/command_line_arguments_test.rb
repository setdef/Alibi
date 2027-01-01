# frozen_string_literal: true

require "fileutils"
require "memory_project"
require "sealed_text"
require "stringio"
require "test_helper"
require "tmpdir"

module Alibi
  class CommandLineArgumentsTest < Minitest::Test
    def setup
      @out = StringIO.new
      @err = StringIO.new
      @folder = Dir.mktmpdir("alibi-arguments-")
      File.write(File.join(@folder, "unsafe"), SealedText.of(%(files "lib/**/*.rb"\npattern "TODO"\n)))
    end

    def teardown
      FileUtils.remove_entry(@folder)
    end

    def test_a_bare_word_is_an_error_that_says_how_to_name_a_file_of_that_name
      assert_equal(2, run_with("unsafe"))
      assert_equal(
        "alibi: unsafe isn't an Alibi command: to check a file of that name, write ./unsafe\n" \
          "alibi: run alibi --help to see how to use Alibi\n",
        @err.string
      )
      assert_empty(@out.string)
    end

    def test_a_file_written_with_a_slash_is_checked
      assert_equal(0, run_with("./unsafe"))
      assert_equal("./unsafe: passed: no matches in 1 file\n", @out.string)
    end

    def test_a_bare_word_after_a_double_dash_is_an_alibi_file
      assert_equal(0, run_with("--", "unsafe"))
      assert_equal("unsafe: passed: no matches in 1 file\n", @out.string)
    end

    private def run_with(*arguments)
      projects = MemoryProject.new(["lib/a.rb", "done\n"])
      CommandLine.new(out: @out, err: @err, folder: @folder, project: projects).run(arguments)
    end
  end
end
