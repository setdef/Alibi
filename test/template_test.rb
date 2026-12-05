# frozen_string_literal: true

require "test_helper"

class TemplateTest < Minitest::Test
  TEXT = "Why is the match necessary here?\nSay what a reader needs to know."
  private_constant(:TEXT)

  def test_has_room_for_the_answer_above_the_text_as_comment_lines
    assert_equal(<<~TEMPLATE, Alibi::Template.new(TEXT).to_s)

      # Why is the match necessary here?
      # Say what a reader needs to know.
      #
      # Write the answer above these lines. Lines that start with # are dropped.
      # To stop and write nothing, leave the answer empty.
    TEMPLATE
  end

  def test_starts_with_the_answer_it_was_given_above_the_text_as_comment_lines
    assert_equal(<<~TEMPLATE, Alibi::Template.new(TEXT, answer: "Tried A.\n  Then B.").to_s)
      Tried A.
        Then B.
      # Why is the match necessary here?
      # Say what a reader needs to know.
      #
      # Write the answer above these lines. Lines that start with # are dropped.
      # To stop and write nothing, leave the answer empty.
    TEMPLATE
  end

  def test_a_file_left_as_it_was_given_is_the_answer_it_was_given
    template = Alibi::Template.new(TEXT, answer: "Tried A.\n  Then B.")

    assert_equal("Tried A.\n  Then B.", template.answer(template.to_s).to_s)
  end

  def test_a_blank_line_in_the_text_is_a_bare_comment_marker
    assert_includes(Alibi::Template.new("First.\n\nSecond.").to_s, "# First.\n#\n# Second.\n")
  end

  def test_an_edited_file_is_an_answer_without_the_comment_lines_of_the_template
    template = Alibi::Template.new(TEXT)
    answer = template.answer("Tried A.\n  # kept\n#{template.to_s.lines.drop(1).join}")

    assert_equal("Tried A.\n  # kept", answer.to_s)
  end

  def test_an_edited_file_that_is_still_the_template_is_an_empty_answer
    template = Alibi::Template.new(TEXT)

    assert_predicate(template.answer(template.to_s), :empty?)
  end

  def test_the_error_for_an_edited_file_that_is_not_utf8_says_it_is_the_editors_file
    error = assert_raises(Alibi::Error) { Alibi::Template.new(TEXT).answer("\xFF") }

    assert_equal("the answer in the editor's file isn't UTF-8 text", error.message)
  end
end
