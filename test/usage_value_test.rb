# frozen_string_literal: true

require "test_helper"

module Alibi
  class UsageValueTest < Minitest::Test
    VALUE = Ferro::UsageLib::Parse::ParseValue
    private_constant(:VALUE)

    def test_a_flag_that_takes_no_value_has_no_strings
      assert_empty(UsageValue.new(VALUE::Bool.new(true)).to_a)
    end

    def test_a_flag_written_once_with_a_value_has_that_string
      assert_equal(["0a916d4"], UsageValue.new(VALUE::String.new("0a916d4")).to_a)
    end

    def test_a_flag_written_again_has_each_string_in_the_order_written
      assert_equal(%w[b a b], UsageValue.new(VALUE::MultiString.new(%w[b a b])).to_a)
    end
  end
end
