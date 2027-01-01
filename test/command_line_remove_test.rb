# frozen_string_literal: true

require "remove_fixtures"

module Alibi
  class CommandLineRemoveTest < Minitest::Test
    include RemoveFixtures

    def test_takes_the_alibi_whose_id_it_is_given_out_and_writes_the_alibi_file_whole_and_sealed
      assert_equal(0, remove(total_id))
      assert_equal(Formats.one.write(alibi_file(*alibis.drop(1))), written)
      assert_empty(@err.string)
    end

    def test_says_which_alibi_it_removed_by_its_id_and_the_command_that_checks_the_alibi_file
      remove(first_tax_id)

      assert_equal("removed the alibi #{first_tax_id} from todo.kdl; to check it, run alibi todo.kdl\n", @out.string)
    end

    def test_takes_out_each_alibi_whose_id_it_is_given_and_leaves_the_others_in_their_order
      assert_equal(0, remove(second_tax_id, total_id))
      assert_equal(Formats.one.write(alibi_file(alibis[1])), written)
      assert_equal(
        "removed the alibis #{total_id} and #{second_tax_id} from todo.kdl; to check it, run alibi todo.kdl\n",
        @out.string
      )
    end

    def test_takes_out_every_alibi_and_leaves_an_alibi_file_with_none
      assert_equal(0, remove(total_id, first_tax_id, second_tax_id))
      assert_equal(Formats.one.write(alibi_file), written)
    end

    def test_an_id_is_an_id_start_in_either_case_and_of_any_length_up_to_the_whole_digest
      longer = AlibiIds.id(SNIPPET, length: 20)

      assert_equal(0, remove(longer.upcase, AlibiIds.digest(TAX, occurrence: 1)))
      assert_equal(Formats.one.write(alibi_file(alibis.last)), written)
    end

    def test_an_id_given_twice_names_its_alibi_once
      remove(total_id, total_id)

      assert_equal("removed the alibi #{total_id} from todo.kdl; to check it, run alibi todo.kdl\n", @out.string)
    end

    def test_takes_out_every_alibi_that_shares_the_id
      share_the_total_id
      remove(total_id)

      assert_equal(Formats.one.write(alibi_file(alibis[1])), written)
    end

    def test_says_that_alibis_share_the_id_and_that_all_of_them_were_removed
      share_the_total_id
      remove(total_id)

      assert_equal(
        "removed the alibi #{total_id} (2 alibis share it, so all of them are removed) from todo.kdl; " \
          "to check it, run alibi todo.kdl\n",
        @out.string
      )
    end

    def test_says_the_id_that_alibis_share_among_the_ids_of_the_others
      share_the_total_id
      remove(first_tax_id, total_id)

      assert_equal(
        "removed the alibis #{total_id} (2 alibis share it, so all of them are removed) and #{first_tax_id} " \
          "from todo.kdl; to check it, run alibi todo.kdl\n",
        @out.string
      )
    end

    def test_names_the_digits_of_each_id_as_a_message_showed_them_before_the_alibi_went
      write("todo.kdl", Formats.one.write(alibi_file(*alike)))
      longer = AlibiIds.id("x46196", length: 8)
      remove(longer)

      assert_equal("removed the alibi #{longer} from todo.kdl; to check it, run alibi todo.kdl\n", @out.string)
    end

    def test_the_alibi_file_it_wrote_no_longer_excuses_the_match
      remove(total_id)
      @out.truncate(0)
      @out.rewind

      assert_equal(1, run_with("todo.kdl"))
      assert_includes(@out.string, "lib/a.rb:1: def total(lines) # TODO\n")
    end

    def test_help_for_remove_is_printed_with_nothing_written
      before = written

      assert_equal(0, run_with("remove", "--help"))
      assert_includes(@out.string, "Usage: alibi remove")
      assert_equal(before, written)
    end
  end
end
