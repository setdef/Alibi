# frozen_string_literal: true

require "digest"

module Alibi
  class Id
    SHORT = 7
    FULL = 64
    public_constant(:SHORT, :FULL)

    def initialize(path:, snippet:, occurrence:)
      # Digest gives US-ASCII, and CanonicalForm refuses any text that isn't labeled UTF-8.
      # Not a counter, which would clash when two people add alibis at once, and not a position, which shifts with
      # every edit.
      @digest = Digest::SHA256.hexdigest("#{path}\0#{snippet.text}\0#{occurrence}").encode(Encoding::UTF_8)
      freeze
    end

    def prefix(length)
      @digest[0, length].to_s
    end

    def start_with?(digits)
      @digest.start_with?(digits.downcase)
    end

    def eql?(other)
      other.prefix(FULL) == @digest
    end

    def hash
      @digest.hash
    end

    def to_s
      prefix(SHORT)
    end
  end
end
