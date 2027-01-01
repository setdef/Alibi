# frozen_string_literal: true

module Alibi
  class SealedFile
    LAST_LINE = /^seal "(?<digest>[^"\n]*)"\r?\n\z/
    private_constant(:LAST_LINE)
    ANY_SEAL = /^seal[ \t]/
    private_constant(:ANY_SEAL)

    def initialize(bytes)
      # Don't turn CRLF into LF here: Seal does, and doing it twice would hide a CR that someone added before a CRLF.
      @text = bytes.b.freeze
      freeze
    end

    def state
      last = LAST_LINE.match(@text)
      return (@text.match?(ANY_SEAL) ? :misplaced : :missing) unless last

      (last[:digest] == Seal.new(last.pre_match).to_s) ? :matches : :mismatched
    end
  end
end
