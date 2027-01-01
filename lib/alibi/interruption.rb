# frozen_string_literal: true

module Alibi
  class Interruption
    def initialize(signals:, windows:, out:, process: Process, signal: Signal)
      # Ruby lists INT on Windows too, where no shell can tell that it ended a process.
      @by_signal = signals.key?("INT") && !windows
      @out = out
      @process = process
      @signal = signal
      freeze
    end

    def end_with(status)
      signal_self if @by_signal && status == ExitStatus::INTERRUPTED
      status
    end

    private def signal_self
      # A shell stops a loop or an `&&` chain only when SIGINT itself ended the child, so Ruby's handler, which raises
      # Interrupt, has to go first. A process that a signal ends doesn't flush its output.
      @out.flush
      @signal.trap("INT", "SYSTEM_DEFAULT")
      @process.kill("INT", @process.pid)
    end
  end
end
