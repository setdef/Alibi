# frozen_string_literal: true

require "digest"

module Alibi
  class Seal
    PREFIX = "alibi seal\n".b.freeze
    private_constant(:PREFIX)

    def initialize(above)
      # Read as bytes, since an alibi file that isn't UTF-8 still has a seal; CRLF as LF, so that a checkout with
      # core.autocrlf gets the digest the file was written with.
      @text = above.b.gsub("\r\n".b, "\n".b).freeze
      @above = above
      freeze
    end

    def to_s
      # The prefix comes first so that `sha256sum` alone can't forge a seal: whoever forges one has to read it in
      # Alibi's source.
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
