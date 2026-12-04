# frozen_string_literal: true

require "alibi_ids"
require "stringio"
require "test_helper"

class AlibiListTest < Minitest::Test
  HEAD = %(files "**/*.c"\npattern "TODO"\n)
  TOTAL = <<~KDL
    alibi "src/invoice.c" {
      snippet "total = sum(lines) // NOLINT"
      reason "`total` mirrors the tax authority's worksheet."
    }
  KDL
  TAX = <<~KDL
    alibi "lib/tax.rb" {
      snippet #"""
        def rate
          0.2 # TODO
        """#
      reason """
        The rate is set by law.

        It changes once a year.
        """
    }
  KDL
  TOTAL_LINES = [
    "alibi #{AlibiIds.id('total = sum(lines) // NOLINT', path: 'src/invoice.c')} src/invoice.c",
    "  total = sum(lines) // NOLINT",
    "  reason:",
    "  `total` mirrors the tax authority's worksheet.",
  ].freeze
  TAX_LINES = [
    "alibi #{AlibiIds.id("def rate\n0.2 # TODO", path: 'lib/tax.rb')} lib/tax.rb",
    "  def rate",
    "  0.2 # TODO",
    "  reason:",
    "  The rate is set by law.",
    "  ",
    "  It changes once a year.",
  ].freeze
  # Snippets whose IDs for the path lib/a.rb share their first seven digits, as test/alibi_id_lengths_test.rb has them.
  SEVEN = %w[x46196 x61974].freeze
  private_constant(:HEAD, :TOTAL, :TAX, :TOTAL_LINES, :TAX_LINES, :SEVEN)

  def test_an_alibi_has_a_line_with_its_id_and_path_then_its_snippet_and_its_reason_indented_by_two_spaces
    assert_equal(TOTAL_LINES, lines(TOTAL))
  end

  def test_each_line_of_a_snippet_and_of_a_reason_is_indented_and_a_blank_line_is_too
    assert_equal(TAX_LINES, lines(TAX))
  end

  def test_a_blank_last_line_of_a_snippet_is_a_line_of_the_list_since_the_id_covers_it
    alibi = %(alibi "lib/a.rb" {\n  snippet "x\\n\\n"\n  reason "Why."\n}\n)

    assert_equal(["alibi #{AlibiIds.id("x\n\n")} lib/a.rb", "  x", "  ", "  reason:", "  Why."], lines(alibi))
  end

  def test_a_blank_line_separates_one_alibi_from_the_next_in_the_order_the_alibi_file_lists_them
    assert_equal([*TAX_LINES, "", *TOTAL_LINES], lines(TAX + TOTAL))
  end

  def test_an_alibi_file_with_no_alibi_has_no_line
    assert_empty(lines(""))
  end

  def test_an_id_has_the_digits_that_tell_it_apart_in_its_alibi_file
    nodes = SEVEN.map { |text| %(alibi "lib/a.rb" {\n  snippet "#{text}"\n  reason "Why #{text}."\n}\n) }

    assert_equal(
      SEVEN.map { |text| "alibi #{AlibiIds.id(text, length: 8)} lib/a.rb" },
      lines(nodes.join).grep(/\Aalibi/)
    )
  end

  def test_a_control_character_in_any_text_is_an_escape
    source = %(#{HEAD}alibi "a\\u{1b}b" {\n  snippet "x\\u{202e}y"\n  reason "r\\rs"\n}\n)
    files = [["n\u001b.kdl", Alibi::AlibiFile.parse(source)], ["b.kdl", Alibi::AlibiFile.parse(HEAD)]]
    list = Alibi::AlibiList.new(files)

    id = AlibiIds.id("x\u202ey", path: "a\u001bb")

    expected = ['n\x1B.kdl', "alibi #{id} a\\x1Bb", '  x\xE2\x80\xAEy', "  reason:", '  r\x0Ds', "", "b.kdl"]

    assert_equal(expected, list.lines)
  end

  def test_with_a_heading_the_name_of_an_alibi_file_comes_first_and_a_blank_line_ends_each_file
    files = [
      ["one.kdl", Alibi::AlibiFile.parse(HEAD + TOTAL)],
      ["none.kdl", Alibi::AlibiFile.parse(HEAD)],
      ["two.kdl", Alibi::AlibiFile.parse(HEAD + TAX + TOTAL)],
    ]

    assert_equal(
      ["one.kdl", *TOTAL_LINES, "", "none.kdl", "", "two.kdl", *TAX_LINES, "", *TOTAL_LINES],
      Alibi::AlibiList.new(files).lines
    )
  end

  def test_write_puts_the_lines_and_counts_no_unread_file
    out = StringIO.new
    list = Alibi::AlibiList.new([["one.kdl", Alibi::AlibiFile.parse(HEAD + TOTAL)]])

    assert_equal(0, list.write(out))
    assert_equal("#{TOTAL_LINES.join("\n")}\n", out.string)
  end

  def test_a_file_that_could_not_be_read_is_nil_and_write_counts_it_and_lists_the_others_with_no_heading
    out = StringIO.new
    list = Alibi::AlibiList.new([nil, ["one.kdl", Alibi::AlibiFile.parse(HEAD + TOTAL)]])

    assert_equal(1, list.write(out))
    assert_equal("#{TOTAL_LINES.join("\n")}\n", out.string)
  end

  def test_without_a_heading_a_single_alibi_file_has_no_line_for_its_name
    list = Alibi::AlibiList.new([["one.kdl", Alibi::AlibiFile.parse(HEAD + TOTAL)]])

    assert_equal(TOTAL_LINES, list.lines)
  end

  private def lines(alibis)
    Alibi::AlibiList.new([["x.kdl", Alibi::AlibiFile.parse("#{HEAD}#{alibis}")]]).lines
  end
end
