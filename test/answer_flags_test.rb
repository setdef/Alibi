# frozen_string_literal: true

require "test_helper"

class AnswerFlagsTest < Minitest::Test
  SPEC = Alibi::UsageSpec.new
  private_constant(:SPEC)

  def test_refuses_the_flags_that_name_a_file_of_answers_in_the_order_the_questions_are_asked
    refusal = flags("--reason-file", "r.txt", "--tried-file", "t.txt").refusal("todo.kdl")

    assert_equal(
      "--tried-file and --reason-file answer one match, and this command line names none: name the match, as " \
        "alibi add todo.kdl PATH:LINE, or leave the flags out to walk each match with no alibi",
      refusal
    )
  end

  def test_refuses_one_flag_in_the_singular
    assert_includes(flags("--evidence-file", "e.txt").refusal("todo.kdl"), "--evidence-file answers one match")
  end

  def test_writes_the_alibi_file_as_a_file_word
    assert_includes(flags("--tried-file", "t.txt").refusal("unsafe"), "as alibi add ./unsafe PATH:LINE")
  end

  def test_refuses_nothing_when_no_flag_names_a_file_of_answers
    assert_nil(flags("--no-input").refusal("todo.kdl"))
  end

  private def flags(*arguments)
    Alibi::AnswerFlags.new(SPEC.read(["add", "todo.kdl", *arguments]))
  end
end
