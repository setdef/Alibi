# frozen_string_literal: true

module Alibi
  class SystemReason
    def initialize(error)
      @error = error
      freeze
    end

    def to_s
      # Ruby adds " @ rb_sysopen - PATH" or " - PATH" to what the system says.
      @error.message.split(/ @ | - /, 2).first.to_s.downcase
    end
  end
end
