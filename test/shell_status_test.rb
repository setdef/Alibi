# frozen_string_literal: true

require "test_helper"

class ShellStatusTest < Minitest::Test
  # Stands in for the Process::Status of a program that has ended: either it exited, or a signal ended it.
  Ended = Struct.new(:exitstatus, :termsig)
  private_constant(:Ended)

  def test_a_program_that_exited_has_its_exit_status
    assert_equal(3, Alibi::ShellStatus.new(Ended.new(3, nil)).code)
  end

  def test_a_program_that_a_signal_ended_has_128_and_the_signals_number
    assert_equal(137, Alibi::ShellStatus.new(Ended.new(nil, 9)).code)
  end
end
