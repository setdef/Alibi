# frozen_string_literal: true

require "test_helper"

module Alibi
  class ErrorTest < Minitest::Test
    def test_its_message_is_its_one_fault
      message = "no `pattern` node: add one, with a regexp"

      assert_equal([message], Error.new(message).faults)
    end
  end
end
