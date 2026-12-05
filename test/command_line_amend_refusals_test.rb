# frozen_string_literal: true

require "amend_fixtures"

# What `alibi amend` refuses, each with nothing written: an alibi file it can't change, a command line it can't use, an
# ID that picks no alibi or several, and answers that change nothing.
class CommandLineAmendRefusalsTest < Minitest::Test
  include AmendFixtures

  NOT_AN_ID = "write 7 to 64 hexadecimal digits, as alibi list shows them"
  private_constant(:NOT_AN_ID)

  def test_an_id_that_starts_no_alibi_is_refused_with_the_command_that_lists_the_ids
    assert_equal(2, amend(*new_answer_flags, id: "0000000"))
    assert_equal(
      "alibi: todo.kdl: no alibi has an ID that starts with 0000000: run alibi list todo.kdl to see the ID of each\n",
      @err.string
    )
  end

  def test_an_id_that_starts_no_alibi_writes_nothing
    before = written
    amend(*new_answer_flags, id: "0000000")

    assert_equal(before, written)
  end

  def test_a_word_that_is_no_hexadecimal_start_is_a_fault_of_the_alibi_file_and_not_of_the_command_line
    assert_equal(2, amend(id: "everything"))
    assert_equal("alibi: todo.kdl: \"everything\" isn't the start of an ID: #{NOT_AN_ID}\n", @err.string)
  end

  def test_an_id_that_starts_the_ids_of_several_alibis_is_refused_with_the_longer_ids
    write("todo.kdl", Alibi::Formats.one.write(alibi_file(*alike)))
    start = AlibiIds.id("x46196")

    assert_equal(2, amend(id: start))
    assert_equal(
      "alibi: todo.kdl: #{start} starts the IDs of 2 alibis, #{AlibiIds.id('x46196', length: 8)} and " \
        "#{AlibiIds.id('x61974', length: 8)}: write more of the ID you mean\n",
      @err.string
    )
  end

  def test_an_id_that_several_alibis_share_is_refused_saying_to_take_them_out_and_add_the_alibi_again
    share_the_total_id
    before = written

    assert_equal(2, amend(*new_answer_flags))
    assert_equal(
      "alibi: 2 alibis in todo.kdl share the ID #{total_id}, so no command can tell them apart: take them out with " \
        "alibi remove todo.kdl #{total_id}, and write the alibi again with alibi add\n",
      @err.string
    )
    assert_equal(before, written)
  end

  def test_answers_that_change_nothing_are_refused_and_nothing_is_written
    before = written

    assert_equal(2, amend(*new_answer_flags(ANSWERS)))
    assert_equal(
      "alibi: no answer of the alibi #{total_id} changed, so nothing was written: give one of --tried-file, " \
        "--evidence-file, --unfixable-file, or --reason-file a file with an answer that differs from the one it has, " \
        "or leave the alibi as it is\n",
      @err.string
    )
    assert_equal(before, written)
  end

  def test_with_no_terminal_and_no_flag_nothing_changes_and_it_is_refused_the_same_way
    assert_equal(2, amend)
    assert_includes(@err.string, "no answer of the alibi #{total_id} changed")
  end

  def test_a_reason_that_another_alibi_has_is_refused_as_any_alibi_file_refuses_it
    before = written

    assert_equal(2, amend(*new_answer_flags(reason: "The first tax.")))
    assert_includes(@err.string, "share a reason")
    assert_equal(before, written)
  end

  def test_an_empty_answer_stops_writing_nothing_and_says_how_to_keep_the_alibi_or_take_it_out
    before = written

    assert_equal(2, amend(*new_answer_flags(NEW_ANSWERS.merge(tried: " "))))
    assert_equal(
      "alibi: nothing was written, since `tried` has no answer: run alibi amend todo.kdl #{total_id} again with " \
        "an answer, or take the alibi out with alibi remove todo.kdl #{total_id}\n",
      @err.string
    )
    assert_equal(before, written)
  end

  def test_two_answers_from_standard_input_are_refused_before_anything_is_written
    before = written

    assert_equal(2, amend("--tried-file", "-", "--reason-file", "-", stdin: "x\n"))
    assert_includes(@err.string, "only one answer can come from standard input")
    assert_equal(before, written)
  end
end
