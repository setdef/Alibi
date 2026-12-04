# frozen_string_literal: true

module Alibi
  class Reason
    def initialize(text)
      @text = text
      # Whitespace is anything Unicode calls it, so a reason of only a no-break
      # space is as blank as one of only spaces.
      @words = text.split(/[[:space:]]+/).reject(&:empty?).freeze
      freeze
    end

    def lines
      @text.each_line(chomp: true).to_a
    end

    def blank?
      @words.empty?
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
