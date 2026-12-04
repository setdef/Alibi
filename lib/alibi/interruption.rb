# frozen_string_literal: true

module Alibi
  class Interruption
    def initialize(signals:, windows:, out:, process: Process, signal: Signal)
      # Ruby's Signal.list has "INT" on Windows too, though a signal sent there ends the process outright
      # and no shell reads it as SIGINT, so the list alone doesn't say.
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
      # A program that catches SIGINT and then exits normally leaves a shell running the rest of a loop or an `&&`
      # chain; only a child that SIGINT ended makes bash stop. Ruby's handler turns the signal into an Interrupt,
      # so the system's default is put back before the signal is sent.
      @out.flush
      @signal.trap("INT", "SYSTEM_DEFAULT")
      @process.kill("INT", @process.pid)
    end
  end
end
