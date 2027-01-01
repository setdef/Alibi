# frozen_string_literal: true

require "list_ids_fixtures"
require "sealed_text"
require "test_helper"

module Alibi
  class ListingTest < Minitest::Test
    include ListIdsFixtures

    def test_writes_the_alibis_of_each_alibi_file_it_could_read_and_passes_when_it_read_them_all
      write("a.kdl", TOTAL)

      assert_equal(0, listing(["a.kdl"]).run)
      assert_equal("#{TOTAL_LINES}\n#{TAX_LINES}", @out.string)
      assert_empty(@err.string)
    end

    def test_still_writes_the_alibis_of_the_others_when_one_could_not_be_read_and_errors
      write("a.kdl", TOTAL)

      assert_equal(2, listing(["missing.kdl", "a.kdl"]).run)
      assert_includes(@out.string, "alibi ")
      assert_equal("alibi: missing.kdl: can't read the alibi file: no such file or directory\n", @err.string)
    end

    def test_with_ids_writes_only_the_alibis_they_pick_with_no_line_for_the_name_of_the_alibi_file
      write("a.kdl", TOTAL)

      assert_equal(0, listing(["a.kdl"], [TAX_ID]).run)
      assert_equal(TAX_LINES, @out.string)
      assert_empty(@err.string)
    end

    def test_with_ids_writes_a_line_for_each_that_picks_none_and_errors_after_writing_the_alibis_the_others_pick
      write("a.kdl", TOTAL)

      assert_equal(2, listing(["a.kdl"], [TAX_ID, "0000000", "1111111"]).run)
      assert_equal(TAX_LINES, @out.string)
      assert_equal(2, @err.string.lines.size)
    end

    def test_with_ids_errors_with_the_line_of_an_alibi_file_that_could_not_be_read_and_nothing_else
      assert_equal(2, listing(["missing.kdl"], [TAX_ID]).run)
      assert_equal("alibi: missing.kdl: can't read the alibi file: no such file or directory\n", @err.string)
      assert_empty(@out.string)
    end

    private def listing(names, ids = [])
      Listing.new(AlibiFiles.new(names, folder: @folder, err: @err), ids:, out: @out, err: @err)
    end
  end
end
