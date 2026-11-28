# frozen_string_literal: true

module Alibi
  class CanonicalForm
    class Comment
      def initialize(text)
        @text = text
        freeze
      end

      def written(indent)
        "#{indent}//#{" #{@text}" unless @text.empty?}\n"
      end
    end
  end
end
