# frozen_string_literal: true

module Alibi
  class Reason
    def initialize(text)
      # Whitespace is anything Unicode calls it, so a no-break space between words counts as any other.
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
