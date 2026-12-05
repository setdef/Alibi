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

  def test_each_starts_its_template_from_the_old_answer_it_was_given_and_from_nothing_when_it_has_none
    questions = Alibi::Questions.new(instead: INSTEAD, answers: { tried: "Old tried.", reason: "Old reason." })
    starts = questions.map { |question| question.template.to_s.lines.first.chomp }

    assert_equal(["Old tried.", "", "", "Old reason."], starts)
  end

  def test_each_shows_the_subject_it_was_given_in_its_template_and_none_when_it_has_none
    shown = Alibi::Questions.new(instead: INSTEAD, subject: "lib/a.rb:2: x # TODO").map do |question|
      question.template.to_s.include?("# lib/a.rb:2: x # TODO\n#\n")
    end

    assert_equal([true] * 4, shown)
    refute(Alibi::Questions.new(instead: INSTEAD).any? { |question| question.template.to_s.include?("lib/a.rb") })
  end

  def test_gives_the_file_that_each_flag_a_request_has_names
    options = { "tried-file": "t.txt", "reason-file": "-" }
    request = Object.new.tap { |object| object.define_singleton_method(:option) { |name| options[name.to_sym] } }
    files = Alibi::Questions.new(instead: INSTEAD).files_in(request)

    assert_equal([%w[tried reason], ["t.txt", "-"]], [files.keys.map(&:to_s), files.values])
  end

  def test_gives_the_flags_of_the_four_in_the_order_they_are_asked_without_asking_for_the_words_that_stop_them
    assert_equal(%w[--tried-file --evidence-file --unfixable-file --reason-file], Alibi::Questions.flags)
  end

  def test_there_are_four
    assert_equal(4, Alibi::Questions.new(instead: INSTEAD).count)
  end
end
