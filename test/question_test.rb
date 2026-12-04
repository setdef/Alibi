# frozen_string_literal: true

require "test_helper"

class QuestionTest < Minitest::Test
  QUESTION = Alibi::Question.new("reason", "Why is the match necessary here?\nSay what a reader needs to know.")
  private_constant(:QUESTION)

  def test_its_name_is_its_to_s
    assert_equal("reason", QUESTION.to_s)
  end

  def test_its_flag_is_its_name_and_file
    assert_equal("--reason-file", QUESTION.flag)
  end

  def test_its_template_has_room_for_the_answer_above_its_text_as_comment_lines
    assert_equal(<<~TEMPLATE, QUESTION.template)

      # Why is the match necessary here?
      # Say what a reader needs to know.
      #
      # Write the answer above these lines. Lines that start with # are dropped.
      # To stop and write nothing, leave the answer empty.
    TEMPLATE
  end

  def test_a_blank_line_in_its_text_is_a_bare_comment_marker
    template = Alibi::Question.new("tried", "First.\n\nSecond.").template

    assert_includes(template, "# First.\n#\n# Second.\n")
  end

  def test_its_stop_says_nothing_was_written_and_to_fix_the_code_instead
    error = QUESTION.stopped

    assert_kind_of(Alibi::Stopped, error)
    assert_equal("nothing was written, since `reason` has no answer: fix the code instead", error.message)
  end

  def test_its_missing_answer_names_the_flag_and_what_it_takes
    error = QUESTION.missing("there is no terminal")

    assert_kind_of(Alibi::Error, error)
    assert_equal(
      "`reason` has no answer, since there is no terminal: pass --reason-file PATH, with - for standard input",
      error.message
    )
  end
end
