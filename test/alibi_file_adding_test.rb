# frozen_string_literal: true

require "test_helper"

# An alibi file with one more alibi, as alibi add makes it: the other alibis in the order they were, and the new one
# after the last alibi for its file, or last.
class AlibiFileAddingTest < Minitest::Test
  ANSWERS = { tried: "A.", evidence: "B.", unfixable: "C." }.freeze
  private_constant(:ANSWERS)

  def test_puts_the_new_alibi_after_the_last_alibi_for_its_file
    file = alibi_file(alibi("lib/a.rb", "a"), alibi("lib/b.rb", "b"), alibi("lib/a.rb", "c"))

    assert_equal(%w[a b c d], snippets(file.adding(alibi("lib/a.rb", "d"))))
    between = alibi_file(alibi("lib/b.rb", "b"), alibi("lib/a.rb", "c")).adding(alibi("lib/b.rb", "e"))

    assert_equal(%w[b e c], snippets(between))
  end

  def test_puts_the_new_alibi_last_when_no_alibi_is_for_its_file
    assert_equal(%w[a b], snippets(alibi_file(alibi("lib/a.rb", "a")).adding(alibi("lib/b.rb", "b"))))
  end

  def test_adds_the_first_alibi_to_an_alibi_file_with_none
    assert_equal(%w[a], snippets(alibi_file.adding(alibi("lib/a.rb", "a"))))
  end

  def test_keeps_the_glob_the_pattern_and_the_about
    text = Alibi::Formats.one.write(alibi_file.adding(alibi("lib/a.rb", "a")))

    assert_includes(text, %(files "lib/**/*.rb"\npattern #"TODO"#\n))
    assert_includes(text, "Every TODO waits.")
  end

  def test_leaves_the_alibi_file_it_was_given_as_it_was
    file = alibi_file(alibi("lib/a.rb", "a"))
    file.adding(alibi("lib/a.rb", "b"))

    assert_equal(%w[a], snippets(file))
  end

  def test_refuses_an_alibi_whose_reason_another_has_as_any_alibi_file_does
    file = alibi_file(alibi("lib/a.rb", "a"))
    error = assert_raises(Alibi::Error) { file.adding(alibi("lib/b.rb", "b", reason: "Why a.")) }

    assert_includes(error.message, "share a reason")
  end

  def test_names_an_alibi_by_the_digits_of_its_id_that_tell_it_apart_in_the_file
    seven = %w[x46196 x61974].map { |snippet| alibi("lib/a.rb", snippet) }
    added = alibi_file(seven.first).adding(seven.last)

    assert_equal(8, added.name_of(seven.last).size)
    assert_equal(7, alibi_file(seven.first).name_of(seven.first).size)
  end

  def test_is_written_by_hand_when_it_has_no_about
    assert_predicate(Alibi::AlibiFile.new(glob: Alibi::Glob.new("**/*"), pattern: Alibi::Pattern.new("x")), :by_hand?)
    refute_predicate(alibi_file, :by_hand?)
  end

  private def snippets(file)
    file.listed.map { |_id, _path, lines, _answers| lines.join }
  end

  private def alibi(path, snippet, reason: "Why #{snippet}.")
    Alibi::AlibiFile::Alibi.new(path:, snippet: Alibi::Snippet.new(snippet), answers: ANSWERS.merge(reason:))
  end

  private def alibi_file(*alibis)
    Alibi::AlibiFile.new(
      glob: Alibi::Glob.new("lib/**/*.rb"), pattern: Alibi::Pattern.new("TODO"), alibis:, about: "Every TODO waits."
    )
  end
end
