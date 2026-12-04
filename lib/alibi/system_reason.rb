# frozen_string_literal: true

module Alibi
  class SystemReason
    def initialize(error)
      @error = error
      freeze
    end

    def to_s
      # Ruby follows the system's reason with " @ rb_sysopen - PATH", which means nothing to someone who ran alibi.
      @error.message.partition(" @ ").first.downcase
    end
  end
end
