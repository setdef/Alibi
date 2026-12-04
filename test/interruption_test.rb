# frozen_string_literal: true

require "test_helper"

class InterruptionTest < Minitest::Test
  POSIX = Signal.list.slice("INT", "TERM").freeze
  NO_INT = Signal.list.slice("TERM").freeze
  private_constant(:POSIX, :NO_INT)

  # Stands in for the output stream, Process, and Signal, and records each call in the order it was made.
  class Calls
    attr_reader :made

    def initialize
      @made = []
    end

    def flush
      @made << [:flush]
    end

    def trap(name, handler)
      @made << [:trap, name, handler]
    end

    def kill(name, pid)
      @made << [:kill, name, pid]
    end

    def pid
      4242
    end
  end
  private_constant(:Calls)

  def setup
    @calls = Calls.new
  end

  def test_an_interrupt_on_a_system_with_posix_signals_flushes_restores_the_system_handler_and_signals_the_process
    interruption(POSIX, windows: false).end_with(Alibi::ExitStatus::INTERRUPTED)

    assert_equal([[:flush], [:trap, "INT", "SYSTEM_DEFAULT"], [:kill, "INT", 4242]], @calls.made)
  end

  def test_an_interrupt_that_the_signal_did_not_end_leaves_the_status_to_exit_with
    assert_equal(130, interruption(POSIX, windows: false).end_with(Alibi::ExitStatus::INTERRUPTED))
  end

  def test_an_interrupt_on_windows_answers_130_and_signals_nothing
    assert_equal(130, interruption(POSIX, windows: true).end_with(Alibi::ExitStatus::INTERRUPTED))
    assert_empty(@calls.made)
  end

  def test_an_interrupt_on_a_system_with_no_int_signal_answers_130_and_signals_nothing
    assert_equal(130, interruption(NO_INT, windows: false).end_with(Alibi::ExitStatus::INTERRUPTED))
    assert_empty(@calls.made)
  end

  def test_any_other_status_is_answered_as_it_is_with_no_signal
    statuses = [Alibi::ExitStatus::PASSED, Alibi::ExitStatus::FAILED, Alibi::ExitStatus::ERRORED]

    assert_equal(statuses, statuses.map { |status| interruption(POSIX, windows: false).end_with(status) })
    assert_empty(@calls.made)
  end

  private def interruption(signals, windows:)
    Alibi::Interruption.new(signals:, windows:, out: @calls, process: @calls, signal: @calls)
  end
end
