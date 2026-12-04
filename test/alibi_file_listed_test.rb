# frozen_string_literal: true

require "alibi_ids"
require "test_helper"

# What an alibi file gives a list: the facts about each alibi, with no layout. Alibi::AlibiList lays them out.
class AlibiFileListedTest < Minitest::Test
  HEAD = %(files "**/*.rb"\npattern "TODO"\n)
  # Snippets whose IDs for the path lib/a.rb share their first seven digits, as test/alibi_id_lengths_test.rb has them.
  SEVEN = %w[x46196 x61974].freeze
  private_constant(:HEAD, :SEVEN)

  def test_each_alibi_gives_its_id_its_path_the_lines_of_its_snippet_and_each_answer_with_its_lines
    alibi = %(alibi "lib/a.rb" {\n  snippet "x\\n\\n  y\\n\\n"\n  reason "Why,\\n\\nand why."\n}\n)

    assert_equal(
      [[AlibiIds.id("x\n\ny\n\n"), "lib/a.rb", ["x", "", "y", ""], [["reason", ["Why,", "", "and why."]]]]],
      Alibi::AlibiFile.parse("#{HEAD}#{alibi}").listed
    )
  end

  def test_the_alibis_come_in_the_order_the_alibi_file_lists_them
    alibis = %w[b a].map { |text| %(alibi "lib/#{text}.rb" {\n  snippet "#{text}"\n  reason "Why #{text}."\n}\n) }

    assert_equal(%w[lib/b.rb lib/a.rb], Alibi::AlibiFile.parse("#{HEAD}#{alibis.join}").listed.map { |alibi| alibi[1] })
  end

  def test_each_id_has_the_digits_that_tell_it_apart_in_the_alibi_file
    alibis = SEVEN.map { |text| %(alibi "lib/a.rb" {\n  snippet "#{text}"\n  reason "Why #{text}."\n}\n) }

    assert_equal(
      SEVEN.map { |text| AlibiIds.id(text, length: 8) },
      Alibi::AlibiFile.parse("#{HEAD}#{alibis.join}").listed.map(&:first)
    )
  end

  def test_an_alibi_file_with_no_alibi_gives_nothing
    assert_empty(Alibi::AlibiFile.parse(HEAD).listed)
  end

  def test_each_alibi_is_identified_by_its_id_beside_the_digits_that_name_it_and_what_a_list_shows_of_it
    alibi_file = Alibi::AlibiFile.parse("#{HEAD}#{seven}")
    ids, shown, listed = alibi_file.identified.transpose

    assert_equal(SEVEN.map { |text| AlibiIds.digest(text) }, ids.map { |id| id.prefix(64) })
    assert_equal(SEVEN.map { |text| AlibiIds.id(text, length: 8) }, shown)
    assert_equal(alibi_file.listed, listed)
  end

  def test_an_alibi_file_with_no_alibi_identifies_nothing
    assert_empty(Alibi::AlibiFile.parse(HEAD).identified)
  end

  private def seven
    SEVEN.sum("") { |text| %(alibi "lib/a.rb" {\n  snippet "#{text}"\n  reason "Why #{text}."\n}\n) }
  end
end
