# frozen_string_literal: true

require "fileutils"
require "open3"
require "rbconfig"
require "recording_launch"
require "shellwords"
require "stringio"
require "test_helper"
require "tmpdir"
require "variables"

module Alibi
  class AskingTest < Minitest::Test
    ABOUT = Question.new("about", "What does the alibi file ban?")
    LIB = File.expand_path("../lib", __dir__)
    ASK_TWICE = <<~RUBY
      require "alibi"
      module Alibi
        about = Question.new("about", "What does the alibi file ban?")
        asking = Asking.new(terminal: true)
        puts(asking.answers({ about => "-" }, input: true).ask(about))
        puts(asking.answers({}, input: true).ask(about))
      end
    RUBY
    ASK_HERE = <<~RUBY
      require "alibi"
      module Alibi
        about = Question.new("about", "What does the alibi file ban?")
        puts(Asking.new(terminal: false).answers({ about => "why.txt" }, input: true).ask(about))
      end
    RUBY
    private_constant(:ABOUT, :LIB, :ASK_TWICE, :ASK_HERE)

    def setup
      @folder = Dir.mktmpdir("alibi-asking-")
    end

    def teardown
      FileUtils.remove_entry(@folder)
    end

    def test_takes_an_answer_from_the_file_that_the_flag_names_in_the_folder_it_is_given
      File.write(File.join(@folder, "why.txt"), "It bans X.\n")

      assert_equal("It bans X.", answers({ ABOUT => "why.txt" }).ask(ABOUT))
    end

    def test_takes_an_answer_from_the_file_in_the_folder_it_is_given_beside_no_editor
      File.write(File.join(@folder, "why.txt"), "It bans Y.\n")
      asking = Asking.new(stdin: StringIO.new, terminal: false, folder: @folder)

      assert_equal("It bans Y.", asking.answers({ ABOUT => "why.txt" }, input: true).ask(ABOUT))
    end

    def test_takes_an_answer_from_standard_input_for_a_dash
      assert_equal("From input.", answers({ ABOUT => "-" }, stdin: StringIO.new("From input.\n")).ask(ABOUT))
    end

    def test_takes_an_answer_in_the_editor_when_standard_input_is_a_terminal_and_input_is_welcome
      launch = RecordingLaunch.new { |path| File.write(path, "Written in the editor.\n") }

      assert_equal("Written in the editor.", answers({}, terminal: true, launch:).ask(ABOUT))
      assert_equal("vim", launch.program)
    end

    def test_is_an_error_that_names_the_flag_when_standard_input_is_not_a_terminal
      error = assert_raises(Error) { answers({}, terminal: false).ask(ABOUT) }

      assert_includes(error.message, "standard input isn't a terminal")
      assert_includes(error.message, "--about-file PATH")
    end

    def test_is_an_error_that_says_so_when_no_input_was_passed_though_standard_input_is_a_terminal
      error = assert_raises(Error) { answers({}, terminal: true, input: false).ask(ABOUT) }

      assert_includes(error.message, "--no-input was passed")
    end

    def test_asks_whether_standard_input_is_a_terminal_when_it_is_not_told
      error = assert_raises(Error) { answers({}, terminal: nil).ask(ABOUT) }

      assert_includes(error.message, "standard input isn't a terminal")
    end

    def test_says_why_no_one_can_answer_in_an_editor
      asking = Asking.new(stdin: StringIO.new, terminal: false)

      assert_equal("standard input isn't a terminal", asking.unavailable(input: true))
      assert_equal("--no-input was passed", asking.unavailable(input: false))
    end

    def test_says_nothing_is_unavailable_at_a_terminal_with_input
      assert_nil(Asking.new(stdin: StringIO.new, terminal: true).unavailable(input: true))
    end

    def test_takes_standard_input_the_editor_and_the_temporary_folder_of_the_program_when_it_is_given_none
      # Starts another process, because every test shares this one's standard input and environment.
      script = File.join(@folder, "editor.rb")
      File.write(script, "File.write(ARGV.last, %(Written by a program.\\n) + File.read(ARGV.last))\n")
      env = { VISUAL: Shellwords.join([RbConfig.ruby, script]) }.transform_keys(&:to_s)
      out, status = Open3.capture2(env, RbConfig.ruby, "-I", LIB, "-e", ASK_TWICE, stdin_data: "Piped in.\n")

      assert_equal(["Piped in.\nWritten by a program.\n", 0], [out.delete("\r"), status.exitstatus])
    end

    def test_reads_a_relative_file_from_the_folder_where_the_program_runs_when_it_is_given_none
      File.write(File.join(@folder, "why.txt"), "It bans Z.\n")
      out, status = Open3.capture2(RbConfig.ruby, "-I", LIB, "-e", ASK_HERE, chdir: @folder)

      assert_equal(["It bans Z.\n", 0], [out.delete("\r"), status.exitstatus])
    end

    private def answers(files, stdin: StringIO.new, terminal: false, input: true, launch: RecordingLaunch.new)
      editor = Editor.new(env: Variables.new(visual: "vim"), launch:, tmpdir: @folder)
      options = { stdin:, editor:, folder: @folder }
      options[:terminal] = terminal unless terminal.nil?
      Asking.new(**options).answers(files, input:)
    end
  end
end
