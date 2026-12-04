# frozen_string_literal: true

require "test_helper"

class InteractiveTest < Minitest::Test
  QUESTION = Alibi::Question.new("reason", "Why is the match necessary here?")
  private_constant(:QUESTION)

  # Stands in for the editor, and records each question it was asked.
  class Editor
    attr_reader :asked

    def initialize
      @asked = []
    end

    def answer(question)
      @asked << question.to_s
      Alibi::Answer.new("from the editor\n", source: "the editor's file")
    end
  end
  private_constant(:Editor)

  def setup
    @editor = Editor.new
  end

  def test_with_a_terminal_and_input_the_editor_answers
    answer = interactive(terminal: true, input: true).answer(QUESTION)

    assert_equal("from the editor", answer.to_s)
    assert_equal(["reason"], @editor.asked)
  end

  def test_with_no_terminal_it_is_an_error_that_names_the_flag
    error = assert_raises(Alibi::Error) { interactive(terminal: false, input: true).answer(QUESTION) }

    assert_equal(QUESTION.missing("standard input isn't a terminal").message, error.message)
    assert_empty(@editor.asked)
  end

  def test_with_no_input_it_is_an_error_that_names_the_flag_even_at_a_terminal
    error = assert_raises(Alibi::Error) { interactive(terminal: true, input: false).answer(QUESTION) }

    assert_equal(QUESTION.missing("--no-input was passed").message, error.message)
    assert_empty(@editor.asked)
  end

  def test_with_no_input_and_no_terminal_the_error_says_no_input_was_passed
    error = assert_raises(Alibi::Error) { interactive(terminal: false, input: false).answer(QUESTION) }

    assert_equal(QUESTION.missing("--no-input was passed").message, error.message)
  end

  private def interactive(terminal:, input:)
    Alibi::Interactive.new(terminal:, input:, editor: @editor)
  end
end
