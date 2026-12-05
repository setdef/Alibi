# frozen_string_literal: true

require "test_helper"

# How the usage spec reads the command `amend`: its alibi file, its ID, which is no alibi file, and its answer flags.
class UsageSpecAmendTest < Minitest::Test
  SPEC = Alibi::UsageSpec.new
  private_constant(:SPEC)

  def test_amend_as_the_first_argument_is_the_command_with_its_alibi_file_its_id_and_its_answer_flags
    parsed = SPEC.read(%w[amend a.kdl 0a916d4 --tried-file t.txt --reason-file -])

    assert_predicate(parsed, :amend?)
    assert_equal(
      [["a.kdl"], ["0a916d4"], ["t.txt"], ["-"]],
      [parsed.alibi_files, parsed.values("id"), parsed.values("tried-file"), parsed.values("reason-file")]
    )
  end

  def test_an_id_has_no_dot_and_no_slash_and_is_no_word_that_a_request_refuses
    parsed = SPEC.read(%w[amend a.kdl 0a916d4])

    assert_empty(parsed.unseparated_files - ["a.kdl"])
    assert_equal("0a916d4", Alibi::Request.new(parsed).amend.id)
  end

  def test_a_second_id_is_a_fault
    error = assert_raises(Alibi::UsageError) { SPEC.read(%w[amend a.kdl 0a916d4 3716f88]) }

    assert_equal(["unexpected word: 3716f88"], error.faults)
  end

  def test_each_answer_flag_is_a_fault_when_it_is_given_twice_and_names_the_flag
    %w[--tried-file --evidence-file --unfixable-file --reason-file].each do |flag|
      error = assert_raises(Alibi::UsageError) { SPEC.read(["amend", "a.kdl", "0a916d4", flag, "x", flag, "y"]) }

      assert_equal(["#{flag} was given 2 times: give it once"], error.faults)
    end
  end

  def test_no_input_is_a_flag_of_amend
    assert(SPEC.read(%w[amend a.kdl 0a916d4 --no-input]).flag?("no-input"))
  end

  def test_the_hint_for_a_command_line_that_starts_with_amend_is_the_help_of_amend
    assert_equal("run alibi amend --help to see how to use alibi amend", SPEC.hint(%w[amend a.kdl --bogus]))
  end

  def test_the_help_of_amend_lists_each_answer_flag_and_what_it_answers
    help = SPEC.help("amend")

    assert_match(/\ARe-ask the four questions of an alibi/, help)
    %w[tried evidence unfixable reason].each { |name| assert_includes(help, "--#{name}-file <PATH>") }
  end
end
