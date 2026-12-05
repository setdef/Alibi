# frozen_string_literal: true

require "list_ids_fixtures"
require "test_helper"

# `alibi list FILE --id ID`, which lists only the alibis whose IDs the values start.
class CommandLineListIdsTest < Minitest::Test
  include ListIdsFixtures

  LONG_TOTAL_ID = AlibiIds.id("total = sum(lines) // NOLINT", path: "src/invoice.c", length: 20)
  private_constant(:LONG_TOTAL_ID)

  def test_an_id_lists_only_the_alibi_it_starts_with_no_line_for_the_name_of_the_alibi_file
    write("a.kdl", TOTAL)

    assert_equal(0, run_with("list", "a.kdl", "--id", TOTAL_ID))
    assert_equal(TOTAL_LINES, @out.string)
    assert_empty(@err.string)
  end

  def test_several_ids_list_their_alibis_in_the_order_the_alibi_file_lists_them_each_once
    write("a.kdl", TOTAL)
    ids = ["--id", TAX_ID, "--id=#{TOTAL_ID}", "--id", TAX_ID, "--id", LONG_TOTAL_ID]

    assert_equal(0, run_with("list", "a.kdl", *ids))
    assert_equal("#{TOTAL_LINES}\n#{TAX_LINES}", @out.string)
    assert_empty(@err.string)
  end

  def test_an_id_may_come_before_the_alibi_file
    write("a.kdl", TOTAL)

    assert_equal(0, run_with("list", "--id", TAX_ID, "a.kdl"))
    assert_equal(TAX_LINES, @out.string)
  end

  def test_the_alibis_that_other_ids_pick_are_still_listed_after_an_id_that_starts_no_alibi
    write("a.kdl", TOTAL)

    assert_equal(2, run_with("list", "a.kdl", "--id", TOTAL_ID, "--id", "0000000"))
    assert_equal(TOTAL_LINES, @out.string)
    assert_includes(@err.string, "no alibi has an ID that starts with 0000000")
  end
end
