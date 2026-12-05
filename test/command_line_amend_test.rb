# frozen_string_literal: true

require "amend_fixtures"

# `alibi amend FILE ID`, which asks the four questions of one alibi again and writes the answers in its place.
class CommandLineAmendTest < Minitest::Test
  include AmendFixtures

  def test_takes_each_answer_from_the_file_its_flag_names_and_writes_the_alibi_file_whole_and_sealed
    assert_equal(0, amend(*new_answer_flags))
    assert_equal(Alibi::Formats.one.write(amended(**NEW_ANSWERS)), written)
    assert_empty(@err.string)
  end

  def test_says_which_alibi_it_amended_by_its_id_which_answers_changed_and_the_command_that_checks_it
    amend(*new_answer_flags)

    assert_equal(
      "amended the alibi #{total_id} in todo.kdl, changing tried, evidence, unfixable, and reason; " \
        "to check it, run alibi todo.kdl\n",
      @out.string
    )
  end

  def test_an_answer_that_no_flag_gives_keeps_its_old_value_when_there_is_no_terminal
    assert_equal(0, amend(*new_answer_flags(NEW_ANSWERS.slice(:reason))))
    assert_equal(Alibi::Formats.one.write(amended(reason: NEW_ANSWERS[:reason])), written)
    assert_equal(
      "amended the alibi #{total_id} in todo.kdl, changing reason; to check it, run alibi todo.kdl\n", @out.string
    )
  end

  def test_an_answer_that_is_the_same_as_the_old_one_is_not_a_change
    amend(*new_answer_flags(ANSWERS.slice(:tried).merge(reason: NEW_ANSWERS[:reason])))

    assert_includes(@out.string, "changing reason;")
  end

  def test_the_alibi_keeps_its_id_and_its_place_among_the_other_alibis
    amend(*new_answer_flags(NEW_ANSWERS.slice(:tried)))
    ids = Alibi::AlibiFile.parse(written).listed.map(&:first)

    assert_equal([total_id, first_tax_id, second_tax_id], ids)
  end

  def test_takes_an_answer_from_standard_input_for_a_dash
    assert_equal(0, amend("--reason-file", "-", stdin: "Because of worksheet 7.\n"))
    assert_equal(Alibi::Formats.one.write(amended(reason: "Because of worksheet 7.")), written)
  end

  def test_an_id_is_an_id_start_in_either_case_and_of_any_length_up_to_the_whole_digest
    assert_equal(0, amend(*new_answer_flags(NEW_ANSWERS.slice(:tried)), id: AlibiIds.id(SNIPPET, length: 20).upcase))
    assert_equal(Alibi::Formats.one.write(amended(tried: NEW_ANSWERS[:tried])), written)
  end

  def test_the_alibi_file_it_wrote_passes_a_check_as_it_did
    amend(*new_answer_flags)
    @out.truncate(0)
    @out.rewind

    assert_equal(0, run_with("todo.kdl"))
  end

  def test_the_alibi_file_it_wrote_lists_the_new_answers
    amend(*new_answer_flags(NEW_ANSWERS.slice(:evidence)))
    @out.truncate(0)
    @out.rewind
    run_with("list", "todo.kdl", "--id", total_id)

    assert_includes(@out.string, "evidence:\n  Issue #44.\n")
  end

  def test_help_for_amend_is_printed_with_nothing_written
    before = written

    assert_equal(0, run_with("amend", "--help"))
    assert_includes(@out.string, "Usage: alibi amend")
    assert_equal(before, written)
  end
end
