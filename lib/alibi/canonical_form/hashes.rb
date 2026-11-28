# frozen_string_literal: true

module Alibi
  class CanonicalForm
    class Hashes
      def initialize(text, quotes)
        runs = text.scan(/(?=#{quotes}(#*))/o).flatten
        @longest = runs.max_by(&:size).to_s.size
        freeze
      end

      def to_s
        # A raw string ends at its quotes and as many hashes as it opened with, so one more hash than the longest run
        # that follows the quotes in the text can't end it early.
        "#" * (@longest + 1)
      end
    end
  end
end
