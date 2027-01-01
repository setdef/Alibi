# frozen_string_literal: true

module Alibi
  class Reason
    def initialize(text)
      # `\s` would miss whitespace outside ASCII, such as a no-break space.
      @words = text.split(/[[:space:]]+/).reject(&:empty?).freeze
      freeze
    end

    def eql?(other)
      other.same_words?(@words)
    end

    def same_words?(words)
      @words == words
    end

    def hash
      @words.hash
    end
  end
end
