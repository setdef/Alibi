# frozen_string_literal: true

module Alibi
  class ShellStatus
    OF_SIGNAL = 128
    private_constant(:OF_SIGNAL)

    def initialize(status)
      @status = status
      freeze
    end

    def code
      @status.exitstatus || (Integer(@status.termsig) + OF_SIGNAL)
    end
  end
end
