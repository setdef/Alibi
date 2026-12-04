# frozen_string_literal: true

module Alibi
  module ExitStatus
    PASSED = 0
    FAILED = 1
    ERRORED = 2
    public_constant(:PASSED, :FAILED, :ERRORED)
  end
end
