# frozen_string_literal: true

require "test_helper"

# How the usage spec reads the command `remove`: its alibi file, and its IDs, which are no alibi files.
class UsageSpecRemoveTest < Minitest::Test
  SPEC = Alibi::UsageSpec.new
  private_constant(:SPEC)

  def test_remove_as_the_first_argument_is_the_command_with_its_alibi_file_and_its_ids
    parsed = SPEC.read(%w[remove a.kdl 0a916d4 3716f88])

    assert_predicate(parsed, :remove?)
    assert_equal([["a.kdl"], %w[0a916d4 3716f88]], [parsed.alibi_files, parsed.values("id")])
  end

  def test_an_id_has_no_dot_and_no_slash_and_is_no_word_that_a_request_refuses
    parsed = SPEC.read(%w[remove a.kdl 0a916d4])

    assert_empty(parsed.unseparated_files - ["a.kdl"])
    assert_equal("a.kdl", Alibi::Request.new(parsed).remove.alibi_file)
  end

  def test_a_word_with_no_dot_and_no_slash_in_the_place_of_the_alibi_file_is_still_refused
    parsed = SPEC.read(%w[remove 0a916d4])
    error = assert_raises(Alibi::UsageError) { Alibi::Request.new(parsed) }

    assert_equal("0a916d4 isn't an Alibi command: to check a file of that name, write ./0a916d4", error.message)
  end

  def test_the_alibi_file_may_follow_the_separator_and_the_ids_follow_it
    parsed = SPEC.read(%w[remove -- unsafe 0a916d4])

    assert_equal([["unsafe"], ["0a916d4"]], [parsed.alibi_files, parsed.values("id")])
  end

  def test_stale_is_a_flag_that_takes_no_value_and_names_no_id
    parsed = SPEC.read(%w[remove a.kdl --stale])

    assert(parsed.flag?("stale"))
    assert_equal([["a.kdl"], []], [parsed.alibi_files, parsed.values("id")])
  end

  def test_an_option_that_remove_has_not_is_a_fault
    error = assert_raises(Alibi::UsageError) { SPEC.read(%w[remove a.kdl 0a916d4 --tried-file t.txt]) }

    assert_equal(["Invalid flag `--tried-file`: no such flag"], error.faults)
  end

  def test_the_hint_for_a_command_line_that_starts_with_remove_is_the_help_of_remove
    assert_equal("run alibi remove --help to see how to use alibi remove", SPEC.hint(%w[remove a.kdl --bogus]))
  end

  def test_the_help_of_remove_is_its_own_page
    assert_match(/\ATake alibis out of an alibi file/, SPEC.help("remove"))
    assert_includes(SPEC.help("remove"), "  [ID]…   The ID of an alibi to remove")
  end
end
