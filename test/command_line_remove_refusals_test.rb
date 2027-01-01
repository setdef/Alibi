# frozen_string_literal: true

require "remove_fixtures"

module Alibi
  class CommandLineRemoveRefusalsTest < Minitest::Test
    include RemoveFixtures

    HINT = "alibi: run alibi remove --help to see how to use alibi remove\n"
    NOT_AN_ID = "write 7 to 64 hexadecimal digits, as alibi list shows them"
    private_constant(:HINT, :NOT_AN_ID)

    def test_an_id_that_starts_no_alibi_is_refused_with_the_command_that_lists_the_ids
      assert_equal(2, remove("0000000"))
      assert_equal(
        "alibi: todo.kdl: no alibi has an ID that starts with 0000000: run alibi list todo.kdl to see the ID of each\n",
        @err.string
      )
    end

    def test_an_id_that_starts_no_alibi_writes_nothing_and_says_nothing_on_standard_output
      before = written
      remove("0000000")

      assert_equal(before, written)
      assert_empty(@out.string)
    end

    def test_one_id_that_starts_no_alibi_stops_the_command_though_the_others_name_alibis
      before = written

      assert_equal(2, remove(total_id, "0000000"))
      assert_equal(before, written)
      assert_empty(@out.string)
    end

    def test_says_each_fault_when_several_ids_are_wrong
      assert_equal(2, remove("0000000", "0a916d", "0000000"))
      assert_equal(
        [
          "alibi: todo.kdl: no alibi has an ID that starts with 0000000: run alibi list todo.kdl to see the ID of each",
          "alibi: todo.kdl: \"0a916d\" isn't the start of an ID: #{NOT_AN_ID}",
        ],
        @err.string.lines(chomp: true)
      )
    end

    def test_an_id_that_starts_the_ids_of_several_alibis_is_refused_with_the_longer_ids
      write("todo.kdl", Formats.one.write(alibi_file(*alike)))
      before = written
      start = AlibiIds.id("x46196")

      assert_equal(2, remove(start))
      assert_equal(
        "alibi: todo.kdl: #{start} starts the IDs of 2 alibis, #{AlibiIds.id('x46196', length: 8)} and " \
          "#{AlibiIds.id('x61974', length: 8)}: write more of the ID you mean\n",
        @err.string
      )
      assert_equal(before, written)
    end

    def test_an_alibi_file_that_does_not_exist_is_refused_with_the_command_that_writes_one
      assert_equal(2, run_with("remove", "none.kdl", total_id))
      assert_equal(
        "alibi: none.kdl doesn't exist: write it first with alibi init none.kdl --files=GLOB --pattern=REGEX\n",
        @err.string
      )
    end

    def test_an_alibi_file_written_by_hand_is_refused_and_left_as_it_is
      write("hand.kdl", %(files "lib/**/*.rb"\npattern "TODO"\n))

      assert_equal(2, run_with("remove", "hand.kdl", total_id))
      assert_equal(
        "alibi: hand.kdl: was written by hand, and Alibi reads only an alibi file that it wrote and sealed: " \
          "move it aside, run alibi init hand.kdl " \
          "--files=GLOB --pattern=REGEX with its glob and pattern, then run alibi add hand.kdl, which walks each " \
          "match\n",
        @err.string
      )
      assert_equal(%(files "lib/**/*.rb"\npattern "TODO"\n), written("hand.kdl"))
    end

    def test_an_alibi_file_that_something_other_than_alibi_changed_is_refused_as_a_check_refuses_it
      write("todo.kdl", written.sub("Every TODO", "Each TODO"))

      assert_equal(2, remove(total_id))
      assert_match(/\Aalibi: todo\.kdl: the seal doesn't match the text above it: /, @err.string)
    end

    def test_a_command_line_with_no_id_is_refused_saying_what_to_write_with_the_hint
      assert_equal(2, remove)
      assert_equal(
        "alibi: alibi remove needs the alibis to remove: write alibi remove todo.kdl ID, with the ID that a message " \
          "about each alibi shows, or alibi remove todo.kdl --stale\n#{HINT}",
        @err.string
      )
    end

    def test_a_command_line_with_an_option_and_no_alibi_file_is_refused_with_the_hint
      assert_equal(2, run_with("remove", "--no-input"))
      assert_operator(@err.string, :end_with?, HINT)
    end

    def test_an_id_with_no_alibi_file_is_taken_for_the_alibi_file_and_refused_as_a_word_that_is_no_command
      assert_equal(2, run_with("remove", total_id))
      assert_equal(
        "alibi: #{total_id} isn't an Alibi command: to check a file of that name, write ./#{total_id}\n#{HINT}",
        @err.string
      )
    end

    def test_a_bare_remove_prints_the_help_of_remove_and_nothing_else
      assert_equal(2, run_with("remove"))
      assert_match(/\ATake alibis out of an alibi file/, @err.string)
      refute_includes(@err.string, "alibi:")
    end

    def test_a_word_that_is_no_hexadecimal_start_is_a_fault_of_the_alibi_file_and_not_of_the_command_line
      assert_equal(2, remove("everything"))
      assert_equal("alibi: todo.kdl: \"everything\" isn't the start of an ID: #{NOT_AN_ID}\n", @err.string)
    end
  end
end
