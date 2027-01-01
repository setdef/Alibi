# frozen_string_literal: true

require "test_helper"

module Alibi
  class StoppedAtQuestionTest < Minitest::Test
    def test_is_a_stop_with_the_message_it_was_given_as_its_one_fault
      error = StoppedAtQuestion.new("nothing was written")

      assert_kind_of(Stopped, error)
      assert_equal(["nothing was written"], error.faults)
    end
  end
end
