# frozen_string_literal: true

require "alibi_ids"
require "sealed_text"
require "test_helper"

# What an alibi file gives a list: the facts about each alibi, with no layout. Alibi::AlibiList lays them out.
class AlibiFileListedTest < Minitest::Test
  include(SealedText)

  HEAD = %(files "**/*.rb"\npattern "TODO"\n)
  # Snippets whose IDs for the path lib/a.rb share their first seven digits, as test/alibi_id_lengths_test.rb has them.
  SEVEN = %w[x46196 x61974].freeze
  private_constant(:HEAD, :SEVEN)

  def test_each_alibi_gives_its_id_its_path_the_lines_of_its_snippet_and_each_answer_with_its_lines
    alibi = %(alibi "lib/a.rb" {\n  snippet "x\\n\\n  y\\n\\n"\n  reason "Why,\\n\\nand why."\n}\n)

    assert_equal(
      [[AlibiIds.id("x\n\ny\n\n"), "lib/a.rb", ["x", "", "y", ""], SealedText.listed(["Why,", "", "and why."])]],
      Alibi::AlibiFile.parse(sealed("#{HEAD}#{alibi}")).listed
    )
  end

  def test_the_alibis_come_in_the_order_the_alibi_file_lists_them
    alibis = %w[b a].map { |text| %(alibi "lib/#{text}.rb" {\n  snippet "#{text}"\n  reason "Why #{text}."\n}\n) }

    assert_equal(
      %w[lib/b.rb lib/a.rb],
      Alibi::AlibiFile.parse(sealed("#{HEAD}#{alibis.join}")).listed.map do |alibi|
        alibi[1]
      end
    )
  end

  def test_each_id_has_the_digits_that_tell_it_apart_in_the_alibi_file
    alibis = SEVEN.map { |text| %(alibi "lib/a.rb" {\n  snippet "#{text}"\n  reason "Why #{text}."\n}\n) }

    assert_equal(
      SEVEN.map { |text| AlibiIds.id(text, length: 8) },
      Alibi::AlibiFile.parse(sealed("#{HEAD}#{alibis.join}")).listed.map(&:first)
    )
  end

  def test_an_alibi_file_with_no_alibi_gives_nothing
    assert_empty(Alibi::AlibiFile.parse(sealed(HEAD)).listed)
  end

  def test_the_alibis_among_some_ids_are_listed_as_they_are_among_all
    assert_equal([alibi_file.listed.first], alibi_file.listed_among(ids_starting(AlibiIds.id(SEVEN.first, length: 8))))
  end

  def test_the_alibis_among_ids_are_listed_in_the_order_the_alibi_file_lists_them
    ids = alibi_file.ids_starting(AlibiIds.id(SEVEN.first)).keys.reverse

    assert_equal(alibi_file.listed, alibi_file.listed_among(Set.new(ids)))
  end

  def test_the_alibis_among_no_id_are_none
    assert_empty(alibi_file.listed_among(Set.new))
  end

  def test_the_ids_that_start_with_shared_digits_are_each_given_with_the_digits_that_tell_it_apart
    shared = alibi_file.ids_starting(AlibiIds.id(SEVEN.first))

    assert_equal(SEVEN.map { |text| AlibiIds.digest(text) }, shared.keys.map { |id| id.prefix(64) })
    assert_equal(SEVEN.map { |text| AlibiIds.id(text, length: 8) }, shared.values)
  end

  def test_more_digits_start_one_id
    shown = AlibiIds.id(SEVEN.last, length: 8)

    assert_equal([shown], alibi_file.ids_starting(shown).values)
  end

  def test_an_alibi_file_with_no_alibi_has_no_id_that_starts_with_any_digits
    assert_empty(Alibi::AlibiFile.parse(sealed(HEAD)).ids_starting(""))
  end

  private def alibi_file
    Alibi::AlibiFile.parse(sealed("#{HEAD}#{seven}"))
  end

  private def ids_starting(digits)
    Set.new(alibi_file.ids_starting(digits).keys)
  end

  private def seven
    SEVEN.sum("") { |text| %(alibi "lib/a.rb" {\n  snippet "#{text}"\n  reason "Why #{text}."\n}\n) }
  end
end
