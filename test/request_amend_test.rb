# frozen_string_literal: true

require "test_helper"

# What a request for the command `amend` holds and refuses, beside what any request does.
class RequestAmendTest < Minitest::Test
  AMEND_FIRST = "amend is a command only as the first argument: to check a file of that name, write ./amend"
  NO_ID = "alibi amend needs the alibi to amend: write alibi amend a.kdl ID, with the ID that a message about the " \
    "alibi shows"
  NO_FILE = "alibi amend needs the alibi file and the alibi to amend: write alibi amend FILE.kdl ID"
  private_constant(:AMEND_FIRST, :NO_ID, :NO_FILE)

  def test_amend_that_isnt_first_is_a_command_in_the_wrong_place_and_an_error_as_list_is
    error = assert_raises(Alibi::UsageError) { request(files_before_separator: ["a.kdl", "amend"]) }

    assert_equal(AMEND_FIRST, error.message)
  end

  def test_the_command_amend_is_asked_for_by_its_request_alone
    request = request(command: "amend", flags: { id: ["0a916d4"] }, files_before_separator: ["a.kdl"])

    assert_predicate(request.amend, :asked?)
    refute_predicate(request.remove, :asked?)
    refute_predicate(request, :list?)
  end

  def test_the_alibi_file_and_the_id_are_the_ones_the_command_line_names
    request = request(command: "amend", flags: { id: ["0a916d4"] }, files_after_separator: ["unsafe"]).amend

    assert_equal(%w[unsafe 0a916d4], [request.alibi_file, request.id])
  end

  def test_the_answer_flags_are_the_files_that_the_command_line_names
    flags = { id: ["0a916d4"], "tried-file": ["t.txt"] }
    request = request(command: "amend", flags:, files_before_separator: ["a.kdl"]).amend

    assert_equal(["t.txt", nil], [request.option("tried-file"), request.option("reason-file")])
  end

  def test_an_editor_may_open_unless_no_input_was_passed
    flags = { id: ["0a916d4"] }
    open = request(command: "amend", flags:, files_before_separator: ["a.kdl"]).amend
    shut = request(command: "amend", flags: flags.merge("no-input": []), files_before_separator: ["a.kdl"]).amend

    assert_equal([true, false], [open.input?, shut.input?])
  end

  def test_a_command_line_with_an_alibi_file_and_no_id_is_refused_saying_which_id_to_write
    error = assert_raises(Alibi::UsageError) { request(command: "amend", files_before_separator: ["a.kdl"]) }

    assert_equal(NO_ID, error.message)
  end

  def test_a_command_line_that_is_not_bare_and_names_no_alibi_file_is_refused_saying_to_name_both
    error = assert_raises(Alibi::UsageError) { request(command: "amend", flags: { id: [] }) }

    assert_equal(NO_FILE, error.message)
  end

  def test_a_bare_amend_is_a_bare_command
    error = assert_raises(Alibi::BareCommand) { request(command: "amend") }

    assert_equal("amend needs arguments, and the command line has none", error.message)
  end

  def test_amend_with_help_needs_neither_an_alibi_file_nor_an_id
    assert_predicate(request(command: "amend", flags: { help: [] }).amend, :asked?)
  end

  private def request(**words)
    Alibi::Request.new(Alibi::ParsedCommandLine.new(**words))
  end
end
