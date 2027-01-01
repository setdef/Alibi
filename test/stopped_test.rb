# frozen_string_literal: true

require "test_helper"

module Alibi
  class StoppedTest < Minitest::Test
    def test_is_an_error_with_the_message_it_was_given_as_its_one_fault
      error = Stopped.new("nothing was written")

      assert_kind_of(Error, error)
      assert_equal(["nothing was written"], error.faults)
    end
  end
end
