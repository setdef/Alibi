# frozen_string_literal: true

require "alibi_ids"
require "test_helper"

# One alibi's answers changed in an alibi file, and how a command says which changed.
class AmendmentTest < Minitest::Test
  ANSWERS = { tried: "A.", evidence: "B.", unfixable: "C.", reason: "D." }.freeze
  private_constant(:ANSWERS)

  def test_the_alibi_file_it_gives_has_the_new_answers_in_the_alibi
    amendment = amendment(ANSWERS.merge(tried: "New."))

    assert_equal(["New."], amendment.alibi_file.listed.first.last.first.last)
  end

  def test_holds_the_answers_the_alibi_has_until_it_is_given_others
    assert_equal(ANSWERS, Alibi::Amendment.for(alibi_file(alibi), alibi.id).answers)
  end

  def test_the_answers_it_gives_are_a_copy_that_changes_nothing_in_it
    amendment = Alibi::Amendment.for(alibi_file(alibi), alibi.id)
    amendment.answers[:tried] = "Changed."

    assert_equal("A.", amendment.answers[:tried])
  end

  def test_holds_the_answers_of_several_lines_as_they_were_written
    alibi = Alibi::AlibiFile::Alibi.new(
      path: "lib/a.rb", snippet: Alibi::Snippet.new("a"), answers: ANSWERS.merge(tried: "One.\n\n  Two.")
    )

    assert_equal("One.\n\n  Two.", Alibi::Amendment.for(alibi_file(alibi), alibi.id).answers[:tried])
  end

  def test_says_the_alibi_by_its_id
    assert_equal("the alibi #{AlibiIds.id('a')}", amendment(ANSWERS.merge(tried: "New.")).said)
  end

  def test_gives_the_alibi_as_the_line_that_a_list_starts_it_with
    assert_equal("alibi #{AlibiIds.id('a')} lib/a.rb", amendment(ANSWERS).subject)
  end

  def test_says_each_answer_that_changed_in_the_order_of_the_questions
    amendment = amendment(ANSWERS.merge(reason: "New reason.", tried: "New tried."))

    assert_equal("tried and reason", amendment.changed)
  end

  def test_says_one_answer_that_changed
    assert_equal("evidence", amendment(ANSWERS.merge(evidence: "New.")).changed)
  end

  def test_says_three_answers_that_changed_with_the_serial_comma
    amendment = amendment(ANSWERS.merge(tried: "T.", evidence: "E.", reason: "R."))

    assert_equal("tried, evidence, and reason", amendment.changed)
  end

  def test_refuses_answers_that_are_all_as_they_were_naming_the_alibi_and_what_to_do
    error = assert_raises(Alibi::Error) { amendment(ANSWERS).alibi_file }

    assert_equal(
      "no answer of the alibi #{AlibiIds.id('a')} changed, so nothing was written: give one of --tried-file, " \
        "--evidence-file, --unfixable-file, or --reason-file a file with an answer that differs from the one it has, " \
        "or leave the alibi as it is",
      error.message
    )
  end

  def test_says_the_id_with_the_digits_that_tell_it_apart_among_the_alibis_of_the_alibi_file
    seven = %w[x46196 x61974].map { |text| alibi(text) }
    amendment = Alibi::Amendment.for(alibi_file(*seven), seven.last.id).with(ANSWERS.merge(tried: "New."))

    assert_equal("the alibi #{AlibiIds.id('x61974', length: 8)}", amendment.said)
  end

  private def amendment(answers)
    Alibi::Amendment.for(alibi_file(alibi), alibi.id).with(answers)
  end

  private def alibi(snippet = "a")
    Alibi::AlibiFile::Alibi.new(path: "lib/a.rb", snippet: Alibi::Snippet.new(snippet), answers: answers_for(snippet))
  end

  private def answers_for(snippet)
    (snippet == "a") ? ANSWERS : ANSWERS.merge(reason: "Why #{snippet}.")
  end

  private def alibi_file(*alibis)
    Alibi::AlibiFile.new(
      glob: Alibi::Glob.new("lib/**/*.rb"), pattern: Alibi::Pattern.new("TODO"), alibis:, about: "Every TODO waits."
    )
  end
end
