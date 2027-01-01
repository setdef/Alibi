# frozen_string_literal: true

require "fileutils"
require "json"
require "rbconfig"
require "test_helper"
require "tmpdir"

module Alibi
  class LaunchTest < Minitest::Test
    RECORD_ARGUMENTS = <<~RUBY
      require "json"
      File.write(ARGV.first, JSON.generate(ARGV.drop(2)))
      exit(Integer(ARGV[1]))
    RUBY
    private_constant(:RECORD_ARGUMENTS)

    def setup
      @folder = Dir.mktmpdir("alibi-launch-")
      @script = File.join(@folder, "record.rb")
      @record = File.join(@folder, "arguments.json")
      File.write(@script, RECORD_ARGUMENTS)
    end

    def teardown
      FileUtils.remove_entry(@folder)
    end

    def test_starts_the_program_with_each_argument_as_given_and_answers_its_status_of_zero
      assert_equal(0, launch([RbConfig.ruby, @script, @record, "0", "a"]))
      assert_equal(["a"], JSON.parse(File.read(@record)))
    end

    def test_passes_an_argument_that_a_shell_would_read_to_the_program_as_it_is
      arguments = ["a b", "x; echo hi", "$HOME", "`id`", "\"q\"", "--wait"]

      launch([RbConfig.ruby, @script, @record, "0", *arguments])

      assert_equal(arguments, JSON.parse(File.read(@record)))
    end

    def test_answers_the_status_a_program_ends_with
      assert_equal(3, launch([RbConfig.ruby, @script, @record, "3"]))
    end

    def test_a_program_that_a_signal_ends_has_the_status_a_shell_shows_for_it
      windows = Gem.win_platform?
      expected = windows ? 0 : Signal.list["KILL"] + 128

      assert_equal(expected, launch([RbConfig.ruby, "-e", "Process.kill(:KILL, Process.pid)"]))
    end

    def test_a_program_name_that_a_shell_would_read_is_never_given_to_one
      # A shell would start, and end with a status of its own.
      assert_raises(SystemCallError) { Launch.new.run("alibi-no-such;program", []) }
    end

    def test_a_program_that_is_not_there_is_the_error_ruby_raises
      program = File.join(@folder, "no-such-editor")

      assert_raises(SystemCallError) { launch([program, "x"]) }
    end

    private def launch(words)
      Launch.new.run(words.first, words.drop(1))
    end
  end
end
