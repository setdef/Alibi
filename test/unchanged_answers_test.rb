# frozen_string_literal: true

require "test_helper"

module Alibi
  class UnchangedAnswersTest < Minitest::Test
    def test_is_an_error_that_says_no_answer_of_the_alibi_changed_and_nothing_was_written
      error = UnchangedAnswers.new("the alibi 0a916d4")

      assert_kind_of(Error, error)
      assert_operator(error.message, :start_with?, "no answer of the alibi 0a916d4 changed, so nothing was written: ")
    end

    def test_names_the_four_flags_that_give_a_file_with_an_answer_and_the_other_way_out
      message = UnchangedAnswers.new("the alibi 0a916d4").message

      assert_operator(
        message,
        :end_with?,
        "give one of --tried-file, --evidence-file, --unfixable-file, or --reason-file a file with an answer that " \
          "differs from the one it has, or leave the alibi as it is"
      )
    end
  end
end
