# frozen_string_literal: true

require "test_helper"

module Alibi
  class ShellStatusTest < Minitest::Test
    Ended = Struct.new(:exitstatus, :termsig)
    private_constant(:Ended)

    def test_a_program_that_exited_has_its_exit_status
      assert_equal(3, ShellStatus.new(Ended.new(3, nil)).code)
    end

    def test_a_program_that_a_signal_ended_has_128_and_the_signals_number
      assert_equal(137, ShellStatus.new(Ended.new(nil, 9)).code)
    end
  end
end
