# frozen_string_literal: true

require "test_helper"

module Alibi
  class RequestRemoveTest < Minitest::Test
    REMOVE_FIRST = "remove is a command only as the first argument: to check a file of that name, write ./remove"
    NO_IDS = "alibi remove needs the alibis to remove: write alibi remove a.kdl ID, with the ID that a message about " \
      "each alibi shows, or alibi remove a.kdl --stale"
    NO_FILE = "alibi remove needs the alibi file and the alibis to remove: write alibi remove FILE.kdl ID, " \
      "or alibi remove FILE.kdl --stale"
    BOTH = "alibi remove takes the IDs of the alibis to remove, or --stale, and this command line has both: write " \
      "alibi remove a.kdl ID, or alibi remove a.kdl --stale"
    private_constant(:REMOVE_FIRST, :NO_IDS, :NO_FILE, :BOTH)

    def test_remove_that_isnt_first_is_a_command_in_the_wrong_place_and_an_error_as_list_is
      error = assert_raises(UsageError) { request(files_before_separator: ["a.kdl", "remove"]) }

      assert_equal(REMOVE_FIRST, error.message)
    end

    def test_the_command_remove_is_a_remove_and_neither_a_list_nor_an_add
      request = request(command: "remove", flags: { id: ["0a916d4"] }, files_before_separator: ["a.kdl"])

      assert_predicate(request.remove, :asked?)
      refute_predicate(request, :list?)
      refute_predicate(request.add, :asked?)
    end

    def test_the_alibi_file_to_change_is_the_one_the_command_line_names
      request = request(command: "remove", flags: { id: ["0a916d4"] }, files_after_separator: ["unsafe"])

      assert_equal("unsafe", request.remove.alibi_file)
    end

    def test_the_ids_are_the_ones_the_command_line_gives_in_the_order_written
      request = request(command: "remove", flags: { id: %w[3716f88 0a916d4] }, files_before_separator: ["a.kdl"])

      assert_equal(%w[3716f88 0a916d4], request.remove.ids)
    end

    def test_a_command_line_with_an_alibi_file_and_no_id_is_refused_saying_which_ids_to_write
      error = assert_raises(UsageError) { request(command: "remove", files_before_separator: ["a.kdl"]) }

      assert_equal(NO_IDS, error.message)
    end

    def test_a_command_line_that_is_not_bare_and_names_no_alibi_file_is_refused_saying_to_name_both
      error = assert_raises(UsageError) { request(command: "remove", flags: { id: [] }) }

      assert_equal(NO_FILE, error.message)
    end

    def test_stale_is_a_request_for_every_alibi_that_matches_nothing_and_names_no_id
      request = request(command: "remove", flags: { stale: [] }, files_before_separator: ["a.kdl"]).remove

      assert_predicate(request, :stale?)
      assert_empty(request.ids)
    end

    def test_ids_are_not_stale
      request = request(command: "remove", flags: { id: ["0a916d4"] }, files_before_separator: ["a.kdl"])

      refute_predicate(request.remove, :stale?)
    end

    def test_ids_and_stale_together_are_refused_saying_to_write_one
      flags = { id: ["0a916d4"], stale: [] }
      error = assert_raises(UsageError) { request(command: "remove", flags:, files_before_separator: ["a.kdl"]) }

      assert_equal(BOTH, error.message)
    end

    def test_stale_with_no_alibi_file_is_refused_saying_to_name_both
      error = assert_raises(UsageError) { request(command: "remove", flags: { stale: [] }) }

      assert_equal(NO_FILE, error.message)
    end

    def test_a_bare_remove_is_a_bare_command
      error = assert_raises(BareCommand) { request(command: "remove") }

      assert_equal("remove needs arguments, and the command line has none", error.message)
    end

    def test_remove_with_help_needs_neither_an_alibi_file_nor_an_id
      request = request(command: "remove", flags: { help: [] })

      assert_predicate(request.remove, :asked?)
    end

    def test_a_command_line_for_another_command_has_nothing_to_refuse
      assert_predicate(request(command: "list", flags: { id: ["0a916d4"] }, files_before_separator: ["a.kdl"]), :list?)
    end

    private def request(**words)
      Request.new(ParsedCommandLine.new(**words))
    end
  end
end
