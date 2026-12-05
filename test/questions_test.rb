# frozen_string_literal: true

require "test_helper"

# The four questions that an alibi's answers answer, in the order #57 asks them.
class QuestionsTest < Minitest::Test
  INSTEAD = "fix the code"
  private_constant(:INSTEAD)

  def test_are_the_four_questions_in_the_order_the_alibi_asks_them
    assert_equal(%w[tried evidence unfixable reason], Alibi::Questions.new(instead: INSTEAD).map(&:to_s))
  end

  def test_each_has_its_flag
    flags = Alibi::Questions.new(instead: INSTEAD).map(&:flag)

    assert_equal(%w[--tried-file --evidence-file --unfixable-file --reason-file], flags)
  end

  def test_each_says_to_do_what_it_was_given_instead_of_answering
    stops = Alibi::Questions.new(instead: INSTEAD).map { |question| question.stopped.message }
    names = %w[tried evidence unfixable reason]
    expected = names.map { |name| "nothing was written, since `#{name}` has no answer: #{INSTEAD}" }

    assert_equal(expected, stops)
  end

  def test_each_shows_its_text_as_lines
    first = Alibi::Questions.new(instead: INSTEAD).first.shown

    assert_equal("  What did you try, to fix the code so that it no longer matches?", first.first)
  end

  def test_there_are_four
    assert_equal(4, Alibi::Questions.new(instead: INSTEAD).count)
  end
end
