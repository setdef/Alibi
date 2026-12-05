# frozen_string_literal: true

require "test_helper"

class UsageFaultTest < Minitest::Test
  USAGE_ERR = Ferro::UsageLib::Error::UsageErr
  private_constant(:USAGE_ERR)

  def test_a_flag_given_too_many_times_says_how_many_times_and_to_give_it_once
    error = USAGE_ERR::VarFlagTooMany.new(name: "files", max: 1, got: 2)

    assert_equal("--files was given 2 times: give it once", Alibi::UsageFault.new(error).to_s)
  end

  def test_the_count_is_how_many_times_the_flag_was_given
    error = USAGE_ERR::VarFlagTooMany.new(name: "pattern", max: 1, got: 5)

    assert_equal("--pattern was given 5 times: give it once", Alibi::UsageFault.new(error).to_s)
  end

  def test_a_flag_given_too_many_times_is_a_repeated_flag_and_no_other_fault_is
    repeated = USAGE_ERR::VarFlagTooMany.new(name: "files", max: 1, got: 2)

    assert_predicate(Alibi::UsageFault.new(repeated), :repeated?)
    refute_predicate(Alibi::UsageFault.new(USAGE_ERR::MissingArg.new("version")), :repeated?)
  end

  def test_any_other_fault_is_in_the_words_of_usage_lib
    error = USAGE_ERR::MissingArg.new("version")

    assert_equal(error.message, Alibi::UsageFault.new(error).to_s)
    assert_equal("Missing required arg: <version>", Alibi::UsageFault.new(error).to_s)
  end
end
