# frozen_string_literal: true

module Alibi
  module ExitStatus
    PASSED = 0
    FAILED = 1
    ERRORED = 2
    INTERRUPTED = 130
    public_constant(:PASSED, :FAILED, :ERRORED, :INTERRUPTED)

    def self.of(passes, named:)
      return ERRORED if passes.size < named

      passes.all? ? PASSED : FAILED
    end
  end
end
