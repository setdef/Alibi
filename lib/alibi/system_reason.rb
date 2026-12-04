# frozen_string_literal: true

module Alibi
  class SystemReason
    def initialize(error)
      @error = error
      freeze
    end

    def to_s
      # Ruby follows the system's reason with " @ rb_sysopen - PATH" or " - PATH", which says nothing to someone who ran
      # alibi, so the reason is the text before the first of them.
      @error.message.split(/ @ | - /, 2).first.to_s.downcase
    end
  end
end
