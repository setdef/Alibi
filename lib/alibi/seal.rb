# frozen_string_literal: true

require "digest"

module Alibi
  class Seal
    PREFIX = "alibi seal\n".b.freeze
    private_constant(:PREFIX)

    def initialize(above)
      # With core.autocrlf, a checkout has CRLF where Alibi wrote LF.
      @text = above.b.gsub("\r\n".b, "\n".b).freeze
      @above = above
      freeze
    end

    def to_s
      # Without the prefix, anyone could make a seal with `sha256sum`.
      # It has no key, since anyone who can run Alibi would have the key.
      "sha256:#{Digest::SHA256.new.update(PREFIX).update(@text).hexdigest}"
    end

    def line
      "seal \"#{self}\"\n"
    end

    def sealed
      "#{@above}#{line}"
    end
  end
end
