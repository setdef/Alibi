# frozen_string_literal: true

require "alibi_ids"
require "test_helper"

# Some alibis of an alibi file taken out, and how a command says which.
class RemovalTest < Minitest::Test
  ANSWERS = { tried: "A.", evidence: "B.", unfixable: "C." }.freeze
  SHARED = "(2 alibis share it, so all of them are removed)"
  private_constant(:ANSWERS, :SHARED)

  def test_the_alibi_file_it_leaves_has_none_of_the_alibis_it_took_out
    file = alibi_file(alibi("a"), alibi("b"))

    assert_equal(%w[b], snippets(removal(file, "a").alibi_file))
  end

  def test_says_one_alibi_by_its_id
    assert_equal("the alibi #{id('a')}", removal(alibi_file(alibi("a"), alibi("b")), "a").said)
  end

  def test_says_several_alibis_by_their_ids_in_the_order_the_alibi_file_lists_them
    file = alibi_file(alibi("a"), alibi("b"), alibi("c"))

    assert_equal("the alibis #{id('a')}, #{id('b')}, and #{id('c')}", removal(file, "c", "a", "b").said)
  end

  def test_says_that_several_alibis_share_an_id_and_that_all_of_them_go
    file = alibi_file(alibi("a"), alibi("a", reason: "Another."), alibi("b"))

    assert_equal("the alibi #{id('a')} #{SHARED}", removal(file, "a").said)
    assert_equal("the alibis #{id('a')} #{SHARED} and #{id('b')}", removal(file, "a", "b").said)
  end

  def test_says_each_id_with_the_digits_the_alibi_file_showed_for_it_before
    seven = %w[x46196 x61974].map { |text| alibi(text) }
    file = alibi_file(*seven)

    removal = Alibi::Removal.new(file, Set.new([seven.last.id]))

    assert_equal("the alibi #{AlibiIds.id('x61974', length: 8)}", removal.said)
  end

  private def removal(file, *snippets)
    Alibi::Removal.new(file, Set.new(snippets.map { alibi(it).id }))
  end

  private def id(snippet)
    AlibiIds.id(snippet, path: "lib/a.rb")
  end

  private def snippets(file)
    file.listed.map { |_id, _path, lines, _answers| lines.join }
  end

  private def alibi(snippet, reason: "Why #{snippet}.")
    Alibi::AlibiFile::Alibi.new(path: "lib/a.rb", snippet: Alibi::Snippet.new(snippet), answers: ANSWERS.merge(reason:))
  end

  private def alibi_file(*alibis)
    Alibi::AlibiFile.new(
      glob: Alibi::Glob.new("lib/**/*.rb"), pattern: Alibi::Pattern.new("TODO"), alibis:, about: "Every TODO waits."
    )
  end
end
