# frozen_string_literal: true

require "list_ids_fixtures"
require "test_helper"

module Alibi
  class CommandLineListIdErrorsTest < Minitest::Test
    include ListIdsFixtures

    def test_an_id_that_starts_no_alibi_is_an_error_that_names_it
      write("a.kdl", TOTAL)

      assert_equal(2, run_with("list", "a.kdl", "--id", "0000000"))
      assert_empty(@out.string)
      assert_equal(
        "alibi: a.kdl: no alibi has an ID that starts with 0000000: run alibi list a.kdl to see the ID of each\n",
        @err.string
      )
    end

    def test_an_id_that_starts_the_ids_of_several_alibis_is_an_error_that_gives_the_longer_ids_and_lists_none
      write("a.kdl", seven)
      word = AlibiIds.id(SEVEN.first)
      longer = SEVEN.map { |text| AlibiIds.id(text, length: 8) }

      assert_equal(2, run_with("list", "a.kdl", "--id", word))
      assert_empty(@out.string)
      assert_equal(
        "alibi: a.kdl: #{word} starts the IDs of 2 alibis, #{longer.first} and #{longer.last}: " \
          "write more of the ID you mean\n",
        @err.string
      )
    end

    def test_an_alibi_file_that_cannot_be_read_is_an_error_that_names_the_file_alone
      assert_equal(2, run_with("list", "missing.kdl", "--id", TOTAL_ID))
      assert_equal("alibi: missing.kdl: can't read the alibi file: no such file or directory\n", @err.string)
      assert_empty(@out.string)
    end

    def test_an_id_with_no_alibi_file_is_an_error_that_says_to_run_the_help_of_list
      assert_equal(2, run_with("list", "--id", TOTAL_ID))
      assert_equal(
        "alibi: --id lists from exactly one alibi file, and this command line names 0 alibi files: " \
          "write alibi list FILE.kdl --id ID\nalibi: run alibi list --help to see how to use alibi list\n",
        @err.string
      )
      assert_empty(@out.string)
    end

    def test_an_id_beside_the_help_flag_prints_the_help_of_list_since_help_added_to_the_end_of_anything_is_help
      assert_equal(0, run_with("list", "--id", TOTAL_ID, "--help"))
      assert_includes(@out.string, "Usage: alibi list ")
      assert_empty(@err.string)
    end

    def test_an_id_with_several_alibi_files_is_an_error_that_lists_nothing
      write("a.kdl", TOTAL)
      write("b.kdl", TOTAL)

      assert_equal(2, run_with("list", "a.kdl", "b.kdl", "--id", TOTAL_ID))
      assert_includes(@err.string, "names 2 alibi files")
      assert_empty(@out.string)
    end

    def test_an_id_that_is_not_the_start_of_an_id_is_an_error_that_lists_nothing_for_it
      write("a.kdl", TOTAL)

      assert_equal(2, run_with("list", "a.kdl", "--id", "abc"))
      assert_equal(
        %(alibi: a.kdl: "abc" isn't the start of an ID: write 7 to 64 hexadecimal digits, as alibi list shows them\n),
        @err.string
      )
      assert_empty(@out.string)
    end

    def test_the_id_flag_is_not_a_flag_of_the_check
      assert_equal(2, run_with("a.kdl", "--id", TOTAL_ID))
      assert_includes(@err.string, "alibi: Invalid flag `--id`: no such flag\n")
    end

    private def seven
      sealed(
        SEVEN.sum(%(files "**/*.rb"\npattern "x"\n)) do |text|
          %(alibi "lib/a.rb" {\n  snippet "#{text}"\n  reason "Why #{text}."\n}\n)
        end
      )
    end
  end
end
