# frozen_string_literal: true

require "test_helper"

# An alibi file with some alibis taken out, as alibi remove makes it: the others in the order they were.
class AlibiFileRemovingTest < Minitest::Test
  ANSWERS = { tried: "A.", evidence: "B.", unfixable: "C." }.freeze
  private_constant(:ANSWERS)

  def test_takes_out_the_alibis_whose_ids_it_is_given_and_keeps_the_others_in_their_order
    alibis = [alibi("lib/a.rb", "a"), alibi("lib/b.rb", "b"), alibi("lib/a.rb", "c")]

    assert_equal(%w[b], snippets(alibi_file(*alibis).removing(Set.new([alibis.first.id, alibis.last.id]))))
  end

  def test_takes_out_one_alibi_and_keeps_the_ones_before_and_after_it
    alibis = [alibi("lib/a.rb", "a"), alibi("lib/b.rb", "b"), alibi("lib/a.rb", "c")]

    assert_equal(%w[a c], snippets(alibi_file(*alibis).removing(Set.new([alibis[1].id]))))
  end

  def test_takes_out_every_alibi_that_has_the_id
    twins = [alibi("lib/a.rb", "a"), alibi("lib/a.rb", "a", reason: "Another.")]
    file = alibi_file(twins.first, alibi("lib/b.rb", "b"), twins.last)

    assert_equal(%w[b], snippets(file.removing(Set.new([twins.first.id]))))
  end

  def test_takes_out_nothing_for_an_id_no_alibi_has
    file = alibi_file(alibi("lib/a.rb", "a"))

    assert_equal(%w[a], snippets(file.removing(Set.new([alibi("lib/z.rb", "z").id]))))
  end

  def test_keeps_the_glob_the_pattern_and_the_about
    only = alibi("lib/a.rb", "a")
    text = Alibi::Formats.one.write(alibi_file(only).removing(Set.new([only.id])))

    assert_includes(text, %(files "lib/**/*.rb"\npattern #"TODO"#\n))
    assert_includes(text, "Every TODO waits.")
  end

  def test_leaves_the_alibi_file_it_was_given_as_it_was
    only = alibi("lib/a.rb", "a")
    file = alibi_file(only)
    file.removing(Set.new([only.id]))

    assert_equal(%w[a], snippets(file))
  end

  def test_the_alibis_left_are_named_by_the_digits_that_tell_them_apart_among_the_alibis_left
    seven = %w[x46196 x61974].map { |snippet| alibi("lib/a.rb", snippet) }
    file = alibi_file(*seven)

    assert_equal(8, file.name_of(seven.last).size)
    assert_equal(7, file.removing(Set.new([seven.first.id])).name_of(seven.last).size)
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
