# frozen_string_literal: true

require "fileutils"
require "recording_launch"
require "test_helper"
require "tmpdir"
require "variables"

class EditorFailuresTest < Minitest::Test
  QUESTION = Alibi::Question.new("reason", "Why is the match necessary here?")
  INSTEAD = "pass --reason-file PATH, with - for standard input"
  private_constant(:QUESTION, :INSTEAD)

  # A launch that can't start the program, as Ruby raises when it isn't there.
  class MissingProgram
    def run(program, _arguments)
      raise(Errno::ENOENT, program)
    end
  end
  private_constant(:MissingProgram)

  def setup
    @tmpdir = Dir.mktmpdir("alibi-editor-failures-")
  end

  def teardown
    FileUtils.remove_entry(@tmpdir)
  end

  def test_an_editor_command_is_split_into_words_as_a_shell_splits_it_but_no_shell_reads_it
    launch = RecordingLaunch.new
    editor(Variables.new(visual: "code --wait \"--user-data-dir=my dir\" 'a b';echo $HOME"), launch).answer(QUESTION)

    assert_equal(["code", "--wait", "--user-data-dir=my dir", "a b;echo", "$HOME", launch.path], launch.started.first)
  end

  def test_a_quoted_program_with_a_space_in_its_path_is_one_word
    launch = RecordingLaunch.new
    editor(Variables.new(editor: "\"C:/Program Files/Editor/ed.exe\" -w"), launch).answer(QUESTION)

    assert_equal(["C:/Program Files/Editor/ed.exe", "-w", launch.path], launch.started.first)
  end

  def test_with_no_visual_and_no_editor_the_error_says_to_set_one_or_pass_the_flag
    launch = RecordingLaunch.new
    error = assert_raises(Alibi::Error) { editor(Variables.new, launch).answer(QUESTION) }

    assert_equal(
      "`reason` has no answer, since neither VISUAL nor EDITOR is set: set one to an editor, or #{INSTEAD}",
      error.message
    )
    assert_empty(launch.started)
  end

  def test_with_no_visual_and_no_editor_nothing_is_made_in_the_temporary_folder
    absent = File.join(@tmpdir, "absent")
    editor = Alibi::Editor.new(env: Variables.new, launch: RecordingLaunch.new, tmpdir: absent)

    # A folder that is not there would raise Errno::ENOENT if the editor were looked for after the folder was made.
    assert_raises(Alibi::Error) { editor.answer(QUESTION) }
  end

  def test_an_editor_that_cant_start_is_not_a_stop_on_purpose
    error = assert_raises(Alibi::Error) { editor(Variables.new(visual: "vim"), MissingProgram.new).answer(QUESTION) }

    refute_kind_of(Alibi::Stopped, error)
  end

  def test_with_no_visual_and_no_editor_the_error_is_not_a_stop_on_purpose
    error = assert_raises(Alibi::Error) { editor(Variables.new, RecordingLaunch.new).answer(QUESTION) }

    refute_kind_of(Alibi::Stopped, error)
  end

  def test_an_editor_command_with_an_unmatched_quote_is_not_a_stop_on_purpose
    error = assert_raises(Alibi::Error) { editor(Variables.new(visual: "vim \"x"), RecordingLaunch.new).answer(QUESTION) }

    refute_kind_of(Alibi::Stopped, error)
  end

  def test_an_editor_command_with_an_unmatched_quote_is_an_error_that_says_so
    launch = RecordingLaunch.new
    error = assert_raises(Alibi::Error) { editor(Variables.new(visual: "vim \"x"), launch).answer(QUESTION) }

    assert_equal(
      "`reason` has no answer, since the editor command `vim \"x` has an unmatched quote: fix it, or #{INSTEAD}",
      error.message
    )
    assert_empty(launch.started)
  end

  def test_an_editor_that_ends_with_a_failure_stops_the_command_and_says_nothing_was_written
    launch = RecordingLaunch.new(status: 1)
    error = assert_raises(Alibi::Stopped) { editor(Variables.new(visual: "vim"), launch).answer(QUESTION) }

    assert_equal("nothing was written, since the editor `vim` ended with status 1", error.message)
    refute_kind_of(Alibi::StoppedAtQuestion, error)
  end

  def test_removes_the_file_after_an_editor_that_ends_with_a_failure
    assert_raises(Alibi::Stopped) do
      editor(Variables.new(visual: "vim"), RecordingLaunch.new(status: 2)).answer(QUESTION)
    end

    assert_empty(Dir.children(@tmpdir))
  end

  def test_an_editor_that_cant_start_is_an_error_that_says_what_to_do
    error = assert_raises(Alibi::Error) { editor(Variables.new(visual: "vim"), MissingProgram.new).answer(QUESTION) }

    cause = "the editor `vim` can't start (no such file or directory)"

    assert_equal(QUESTION.missing(cause, "set VISUAL or EDITOR to one that starts").message, error.message)
  end

  def test_removes_the_file_after_an_editor_that_cant_start
    assert_raises(Alibi::Error) { editor(Variables.new(visual: "vim"), MissingProgram.new).answer(QUESTION) }

    assert_empty(Dir.children(@tmpdir))
  end

  private def editor(env, launch)
    Alibi::Editor.new(env:, launch:, tmpdir: @tmpdir)
  end
end
