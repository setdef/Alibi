# frozen_string_literal: true

require "test_helper"

module Alibi
  class AnswerFlagsTest < Minitest::Test
    SPEC = UsageSpec.new
    private_constant(:SPEC)

    def test_refuses_the_flags_that_name_a_file_of_answers_in_the_order_the_questions_are_asked
      refusal = flags("--reason-file", "r.txt", "--tried-file", "t.txt").refusal("todo.kdl")

      assert_equal(
        "--tried-file and --reason-file can't be used with no match, since a file of answers is for one match: name " \
          "the match, as alibi add todo.kdl PATH:LINE, or give no file of answers to walk each match with no alibi",
        refusal
      )
    end

    def test_refuses_one_flag_alone
      refusal = flags("--evidence-file", "e.txt").refusal("todo.kdl")

      assert_operator(refusal, :start_with?, "--evidence-file can't be used with no match,")
    end

    def test_writes_the_alibi_file_as_a_file_word
      assert_includes(flags("--tried-file", "t.txt").refusal("unsafe"), "as alibi add ./unsafe PATH:LINE")
    end

    def test_refuses_nothing_when_no_flag_names_a_file_of_answers
      assert_nil(flags("--no-input").refusal("todo.kdl"))
    end

    private def flags(*arguments)
      AnswerFlags.new(SPEC.read(["add", "todo.kdl", *arguments]))
    end
  end
end
