# frozen_string_literal: true

require "fileutils"
require "recording_launch"
require "stringio"
require "test_helper"
require "tmpdir"
require "variables"

class AskingTest < Minitest::Test
  ABOUT = Alibi::Question.new("about", "What does the alibi file ban?")
  private_constant(:ABOUT)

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

  def test_takes_an_answer_from_standard_input_for_a_dash
    assert_equal("From input.", answers({ ABOUT => "-" }, stdin: StringIO.new("From input.\n")).ask(ABOUT))
  end

  def test_takes_an_answer_in_the_editor_when_standard_input_is_a_terminal_and_input_is_welcome
    launch = RecordingLaunch.new { |path| File.write(path, "Written in the editor.\n") }

    assert_equal("Written in the editor.", answers({}, terminal: true, launch:).ask(ABOUT))
    assert_equal("vim", launch.program)
  end

  def test_is_an_error_that_names_the_flag_when_standard_input_is_not_a_terminal
    error = assert_raises(Alibi::Error) { answers({}, terminal: false).ask(ABOUT) }

    assert_includes(error.message, "standard input isn't a terminal")
    assert_includes(error.message, "--about-file PATH")
  end

  def test_is_an_error_that_says_so_when_no_input_was_passed_though_standard_input_is_a_terminal
    error = assert_raises(Alibi::Error) { answers({}, terminal: true, input: false).ask(ABOUT) }

    assert_includes(error.message, "--no-input was passed")
  end

  def test_asks_whether_standard_input_is_a_terminal_when_it_is_not_told
    error = assert_raises(Alibi::Error) { answers({}, terminal: nil).ask(ABOUT) }

    assert_includes(error.message, "standard input isn't a terminal")
  end

  private def answers(files, stdin: StringIO.new, terminal: false, input: true, launch: RecordingLaunch.new)
    editor = Alibi::Editor.new(env: Variables.new(visual: "vim"), launch:, tmpdir: @folder)
    options = { stdin:, editor: }
    options[:terminal] = terminal unless terminal.nil?
    Alibi::Asking.new(**options).answers(files, folder: @folder, input:)
  end
end
