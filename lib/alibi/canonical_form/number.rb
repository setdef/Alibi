# frozen_string_literal: true

module Alibi
  class CanonicalForm
    class Number
      def initialize(integer)
        @integer = integer
        freeze
      end

      def written(_indent)
        @integer.to_s
      end
    end
  end
end
