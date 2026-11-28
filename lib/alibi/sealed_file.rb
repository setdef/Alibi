# frozen_string_literal: true

module Alibi
  class SealedFile
    LAST_LINE = /^seal "(?<digest>[^"\n]*)"\n\z/
    private_constant(:LAST_LINE)
    ANY_SEAL = /^seal[ \t]/
    private_constant(:ANY_SEAL)

    def initialize(bytes)
      # CRLF as LF first, as the digest reads it, so that the last line is found the same way on every checkout.
      @text = bytes.b.gsub("\r\n".b, "\n".b).freeze
      freeze
    end

    def state
      last = LAST_LINE.match(@text)
      return (@text.match?(ANY_SEAL) ? :misplaced : :missing) unless last

      (last[:digest] == Seal.new(last.pre_match).to_s) ? :matches : :mismatched
    end
  end
end
