# frozen_string_literal: true

require "test_helper"

class UsageFaultsTest < Minitest::Test
  USAGE_ERR = Ferro::UsageLib::Error::UsageErr
  TWICE = USAGE_ERR::VarFlagTooMany.new(name: "files", max: 1, got: 2)
  MISSING = USAGE_ERR::MissingArg.new("version")
  HELP = Alibi::ParsedCommandLine.new(flags: { help: [] })
  NONE = Alibi::ParsedCommandLine.new
  private_constant(:USAGE_ERR, :TWICE, :MISSING, :HELP, :NONE)

  def test_refuses_with_the_words_of_each_fault_in_order
    error = assert_raises(Alibi::UsageError) { Alibi::UsageFaults.new([MISSING, TWICE]).refuse(NONE) }

    assert_equal(["Missing required arg: <version>", "--files was given 2 times: give it once"], error.faults)
  end

  def test_refuses_a_flag_given_twice_when_the_command_line_has_no_help
    assert_raises(Alibi::UsageError) { Alibi::UsageFaults.new([TWICE]).refuse(NONE) }
  end

  def test_refuses_nothing_for_flags_given_twice_beside_help_since_help_added_to_the_end_of_anything_is_help
    assert_nil(Alibi::UsageFaults.new([TWICE, TWICE]).refuse(HELP))
  end

  def test_refuses_every_fault_beside_help_when_one_is_not_a_flag_given_twice
    error = assert_raises(Alibi::UsageError) { Alibi::UsageFaults.new([MISSING, TWICE]).refuse(HELP) }

    assert_equal(2, error.faults.size)
  end

  def test_refuses_nothing_when_there_is_no_fault
    assert_nil(Alibi::UsageFaults.new([]).refuse(NONE))
  end
end
