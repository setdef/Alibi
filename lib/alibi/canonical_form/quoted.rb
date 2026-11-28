# frozen_string_literal: true

module Alibi
  class CanonicalForm
    class Quoted
      def initialize(text)
        @escaping = Escaping.new(text)
        freeze
      end

      def written(_indent)
        "\"#{@escaping}\""
      end
    end
  end
end
