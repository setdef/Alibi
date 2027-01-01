# frozen_string_literal: true

require "test_helper"

module Alibi
  class InteractiveTest < Minitest::Test
    QUESTION = Question.new("reason", "Why is the match necessary here?")
    private_constant(:QUESTION)

    class Editor
      attr_reader :asked

      def initialize
        @asked = []
      end

      def answer(question)
        @asked << question.to_s
        Answer.new("from the editor\n", source: "the editor's file")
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
      error = assert_raises(Error) { interactive(terminal: false, input: true).answer(QUESTION) }

      assert_equal(QUESTION.missing("standard input isn't a terminal").message, error.message)
      assert_empty(@editor.asked)
    end

    def test_with_no_input_it_is_an_error_that_names_the_flag_even_at_a_terminal
      error = assert_raises(Error) { interactive(terminal: true, input: false).answer(QUESTION) }

      assert_equal(QUESTION.missing("--no-input was passed").message, error.message)
      assert_empty(@editor.asked)
    end

    def test_with_no_input_and_no_terminal_the_error_says_no_input_was_passed
      error = assert_raises(Error) { interactive(terminal: false, input: false).answer(QUESTION) }

      assert_equal(QUESTION.missing("--no-input was passed").message, error.message)
    end

    def test_says_nothing_is_unavailable_at_a_terminal_with_input
      assert_nil(interactive(terminal: true, input: true).unavailable)
    end

    def test_says_why_no_one_can_answer_with_no_terminal
      assert_equal("standard input isn't a terminal", interactive(terminal: false, input: true).unavailable)
    end

    def test_says_no_input_was_passed_first_when_there_is_no_terminal_either
      assert_equal("--no-input was passed", interactive(terminal: true, input: false).unavailable)
      assert_equal("--no-input was passed", interactive(terminal: false, input: false).unavailable)
    end

    private def interactive(terminal:, input:)
      Interactive.new(terminal:, input:, editor: @editor)
    end
  end
end
