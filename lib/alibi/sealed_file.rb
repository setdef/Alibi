# frozen_string_literal: true

module Alibi
  class SealedFile
    LAST_LINE = /^seal "(?<digest>[^"\n]*)"\r?\n\z/
    private_constant(:LAST_LINE)
    ANY_SEAL = /^seal[ \t]/
    private_constant(:ANY_SEAL)

    def initialize(bytes)
      # The bytes as they are, since Seal reads each CRLF as LF itself, and a second reading would also turn the CR and
      # the CRLF of a CR CRLF into one LF, so that a CR added to a line break would leave the digest as it was.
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
