# frozen_string_literal: true

module Alibi
  class CanonicalForm
    class Hashes
      def initialize(text, quotes)
        runs = text.scan(/(?=#{quotes}(#*))/).flatten
        @longest = runs.max_by(&:size).to_s.size
        freeze
      end

      def to_s
        "#" * (@longest + 1)
      end
    end
  end
end
