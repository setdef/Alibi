# frozen_string_literal: true

module Alibi
  class Program
    def initialize(out: $stdout, err: $stderr)
      @out = out
      @err = err
      freeze
    end

    def run(arguments)
      status = CommandLine.new(out: @out, err: @err).run(arguments)
      Interruption.new(signals: Signal.list, windows: Gem.win_platform?, out: @out).end_with(status)
    end
  end
end
