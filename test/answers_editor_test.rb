# frozen_string_literal: true

require "fileutils"
require "rbconfig"
require "shellwords"
require "stringio"
require "test_helper"
require "tmpdir"
require "variables"

# A question answered in a real editor: a Ruby script that the test writes, started as a program, as `$VISUAL` names
# a program. The test runs on Windows too, where starting a program is what differs.
class AnswersEditorTest < Minitest::Test
  QUESTION = Alibi::Question.new("reason", "Why is the match necessary here?")
  private_constant(:QUESTION)

  def setup
    @folder = Dir.mktmpdir("alibi-answers-editor-")
    @tmpdir = File.join(@folder, "tmp")
    FileUtils.mkdir_p(@tmpdir)
    @visual = editor(answer: "Because.\n", status: 0)
  end

  def teardown
    FileUtils.remove_entry(@folder)
  end

  def test_an_editor_that_is_a_program_answers_a_question_and_leaves_no_file_behind
    assert_equal("Because.", answers(terminal: true).ask(QUESTION))
    assert_empty(Dir.children(@tmpdir))
  end

  def test_an_editor_that_ends_with_a_failure_writes_nothing_and_leaves_no_file_behind
    @visual = editor(answer: "Because.\n", status: 1)

    error = assert_raises(Alibi::Stopped) { answers(terminal: true).ask(QUESTION) }

    assert_match(/\Anothing was written, since the editor `.*ruby.*` ended with status 1\z/, error.message)
    assert_empty(Dir.children(@tmpdir))
  end

  def test_with_no_terminal_no_editor_starts
    error = assert_raises(Alibi::Error) { answers(terminal: false).ask(QUESTION) }

    assert_match(/standard input isn't a terminal/, error.message)
    assert_empty(Dir.children(@tmpdir))
  end

  # The value of `$VISUAL` for an editor that writes +answer+ above the template, and ends with +status+.
  private def editor(answer:, status:)
    script = File.join(@folder, "editor#{status}.rb")
    File.write(script, <<~RUBY)
      path = ARGV.last
      File.write(path, #{answer.inspect} + File.read(path))
      exit(#{status})
    RUBY
    Shellwords.join([RbConfig.ruby, script])
  end

  private def answers(terminal:)
    editor = Alibi::Editor.new(env: Variables.new(visual: @visual), launch: Alibi::Launch.new, tmpdir: @tmpdir)
    interactive = Alibi::Interactive.new(terminal:, input: true, editor:)
    Alibi::Answers.new(files: {}, stdin: StringIO.new, folder: @folder, otherwise: interactive)
  end
end
