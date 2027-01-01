# frozen_string_literal: true

require "amend_fixtures"

module Alibi
  class CommandLineAmendUsageTest < Minitest::Test
    include AmendFixtures

    HINT = "alibi: run alibi amend --help to see how to use alibi amend\n"
    private_constant(:HINT)

    def test_an_alibi_file_that_does_not_exist_is_refused_with_the_command_that_writes_one
      assert_equal(2, run_with("amend", "none.kdl", total_id))
      assert_equal(
        "alibi: none.kdl doesn't exist: write it first with alibi init none.kdl --files=GLOB --pattern=REGEX\n",
        @err.string
      )
    end

    def test_an_alibi_file_written_by_hand_is_refused_and_left_as_it_is
      write("hand.kdl", %(files "lib/**/*.rb"\npattern "TODO"\n))

      assert_equal(2, run_with("amend", "hand.kdl", total_id))
      assert_match(/\Aalibi: hand\.kdl: was written by hand, and Alibi reads only /, @err.string)
      assert_equal(%(files "lib/**/*.rb"\npattern "TODO"\n), written("hand.kdl"))
    end

    def test_an_alibi_file_that_something_other_than_alibi_changed_is_refused_as_a_check_refuses_it
      write("todo.kdl", written.sub("Every TODO", "Each TODO"))

      assert_equal(2, amend(*new_answer_flags))
      assert_match(/\Aalibi: todo\.kdl: the seal doesn't match the text above it: /, @err.string)
    end

    def test_a_command_line_with_no_id_is_refused_saying_what_to_write_with_the_hint
      assert_equal(2, run_with("amend", "todo.kdl"))
      assert_equal(
        "alibi: alibi amend needs the alibi to amend: write alibi amend todo.kdl ID, with the ID that a message " \
          "about the alibi shows\n#{HINT}",
        @err.string
      )
    end

    def test_a_command_line_with_an_option_and_no_alibi_file_is_refused_with_the_hint
      assert_equal(2, run_with("amend", "--no-input"))
      assert_operator(@err.string, :end_with?, HINT)
    end

    def test_an_id_with_no_alibi_file_is_taken_for_the_alibi_file_and_refused_as_a_word_that_is_no_command
      assert_equal(2, run_with("amend", total_id))
      assert_equal(
        "alibi: #{total_id} isn't an Alibi command: to check a file of that name, write ./#{total_id}\n#{HINT}",
        @err.string
      )
    end

    def test_a_bare_amend_prints_the_help_of_amend_and_nothing_else
      assert_equal(2, run_with("amend"))
      assert_match(/\ARe-ask the four questions of an alibi/, @err.string)
      refute_match(/^alibi: /, @err.string)
    end

    def test_an_answer_flag_given_twice_is_refused_with_the_hint
      assert_equal(2, amend("--tried-file", "a", "--tried-file", "b"))
      assert_operator(@err.string, :end_with?, HINT)
    end
  end
end
