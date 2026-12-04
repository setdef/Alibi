# frozen_string_literal: true

module Alibi
  module ExitStatus
    PASSED = 0
    FAILED = 1
    ERRORED = 2
    public_constant(:PASSED, :FAILED, :ERRORED)

    def self.of(passes, named:)
      # An error outweighs a failure, and a failure a pass, so one broken alibi file never hides the others' verdicts.
      return ERRORED if passes.size < named

      passes.all? ? PASSED : FAILED
    end
  end
end
