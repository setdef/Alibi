# frozen_string_literal: true

require "test_helper"

module Alibi
  class UsageFaultsTest < Minitest::Test
    USAGE_ERR = Ferro::UsageLib::Error::UsageErr
    TWICE = USAGE_ERR::VarFlagTooMany.new(name: "files", max: 1, got: 2)
    MISSING = USAGE_ERR::MissingArg.new("version")
    private_constant(:USAGE_ERR, :TWICE, :MISSING)

    def test_refuses_with_the_words_of_each_fault_in_order
      error = assert_raises(UsageError) { UsageFaults.new([MISSING, TWICE]).refuse }

      assert_equal(["Missing required arg: <version>", "--files was given 2 times: give it once"], error.faults)
    end

    def test_refuses_nothing_when_there_is_no_fault
      assert_nil(UsageFaults.new([]).refuse)
    end
  end
end
