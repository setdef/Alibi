# frozen_string_literal: true

require "test_helper"

# An alibi file with the answers of one alibi changed, as alibi amend makes it: the alibi where it was, with the same
# path, snippet, and occurrence, and so the same ID.
class AlibiFileAmendingTest < Minitest::Test
  ANSWERS = { tried: "A.", evidence: "B.", unfixable: "C.", reason: "D." }.freeze
  private_constant(:ANSWERS)

  def test_puts_the_new_answers_in_the_alibi_and_leaves_it_where_it_was
    alibis = [alibi("a"), alibi("b"), alibi("c")]
    amended = alibi_file(*alibis).amending(alibis[1].id, ANSWERS.merge(tried: "New.", reason: "Why again."))

    assert_equal(%w[a b c], snippets(amended))
    assert_equal([["A."], ["New."], ["A."]], amended.listed.map { |_id, _path, _lines, answers| answers.first.last })
  end

  def test_the_alibi_keeps_its_id
    alibis = [alibi("a"), alibi("b")]
    amended = alibi_file(*alibis).amending(alibis.first.id, ANSWERS.merge(reason: "Why again."))

    assert_equal(alibi_file(*alibis).listed.map(&:first), amended.listed.map(&:first))
  end

  def test_keeps_the_glob_the_pattern_and_the_about
    alibi = alibi("a")
    text = Alibi::Formats.one.write(alibi_file(alibi).amending(alibi.id, ANSWERS.merge(reason: "Why again.")))

    assert_includes(text, %(files "lib/**/*.rb"\npattern #"TODO"#\n))
    assert_includes(text, "Every TODO waits.")
  end

  def test_leaves_the_alibi_file_it_was_given_as_it_was
    alibi = alibi("a")
    file = alibi_file(alibi)
    file.amending(alibi.id, ANSWERS.merge(reason: "Why again."))

    assert_equal([["reason", ["Why a."]]], file.listed.first.last.drop(3))
  end

  def test_leaves_the_other_alibis_as_they_were_when_the_id_is_none_of_theirs
    alibi = alibi("a")
    amended = alibi_file(alibi).amending(alibi("z").id, ANSWERS.merge(reason: "Why again."))

    assert_equal([["reason", ["Why a."]]], amended.listed.first.last.drop(3))
  end

  def test_refuses_an_answer_that_is_blank_as_any_alibi_does
    alibi = alibi("a")
    error = assert_raises(Alibi::Error) { alibi_file(alibi).amending(alibi.id, ANSWERS.merge(tried: " ")) }

    assert_includes(error.message, "blank")
  end

  def test_refuses_a_reason_that_another_alibi_has_as_any_alibi_file_does
    alibis = [alibi("a"), alibi("b")]
    error = assert_raises(Alibi::Error) { alibi_file(*alibis).amending(alibis.first.id, ANSWERS.merge(reason: "Why b.")) }

    assert_includes(error.message, "share a reason")
  end

  private def snippets(file)
    file.listed.map { |_id, _path, lines, _answers| lines.join }
  end

  private def alibi(snippet)
    Alibi::AlibiFile::Alibi.new(
      path: "lib/a.rb", snippet: Alibi::Snippet.new(snippet), answers: ANSWERS.merge(reason: "Why #{snippet}.")
    )
  end

  private def alibi_file(*alibis)
    Alibi::AlibiFile.new(
      glob: Alibi::Glob.new("lib/**/*.rb"), pattern: Alibi::Pattern.new("TODO"), alibis:, about: "Every TODO waits."
    )
  end
end
