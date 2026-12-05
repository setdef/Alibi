# frozen_string_literal: true

require "test_helper"

# What a request makes of `--id`, which `list` takes: the values as written, and exactly one alibi file to list from.
class RequestIdsTest < Minitest::Test
  ONE_FILE = "--id lists from exactly one alibi file, and this command line names %s: write alibi list FILE.kdl --id ID"
  HELP = Object.new.tap { |spec| spec.define_singleton_method(:help) { |_command = nil| "help" } }
  private_constant(:ONE_FILE, :HELP)

  def test_a_request_that_names_no_id_asks_for_none
    assert_empty(request.ids)
    assert_empty(request(command: "list", files_before_separator: ["a.kdl"]).ids)
  end

  def test_the_ids_after_list_and_an_alibi_file_are_the_ones_to_list_in_that_file_as_written
    ids = %w[0a916d4 3716F88ab abc]
    request = request(command: "list", flags: { id: ids }, files_before_separator: ["a.kdl"])

    assert_equal(ids, request.ids)
    assert_equal(["a.kdl"], request.alibi_files { [] })
  end

  def test_an_id_with_no_alibi_file_is_an_error_that_says_how_to_write_it
    error = assert_raises(Alibi::UsageError) { request(command: "list", flags: { id: ["0a916d4"] }) }

    assert_equal([format(ONE_FILE, "0 alibi files")], error.faults)
  end

  def test_an_id_with_several_alibi_files_is_an_error_that_says_how_many
    error = assert_raises(Alibi::UsageError) do
      request(
        command: "list", flags: { id: ["0a916d4"] }, files_before_separator: ["a.kdl"], files_after_separator: ["b.kdl"]
      )
    end

    assert_equal([format(ONE_FILE, "2 alibi files")], error.faults)
  end

  def test_an_id_beside_the_help_flag_needs_no_alibi_file_since_help_is_what_is_asked_for
    request = request(command: "list", flags: { help: [], id: ["0a916d4"] })

    assert_equal(["help"], request.answers(HELP))
  end

  def test_an_alibi_file_after_the_separator_is_the_one_file_of_an_id
    request = request(command: "list", flags: { id: ["0a916d4"] }, files_after_separator: ["a.kdl"])

    assert_equal(["a.kdl"], request.alibi_files { [] })
  end

  private def request(**)
    Alibi::Request.new(Alibi::ParsedCommandLine.new(**))
  end
end
