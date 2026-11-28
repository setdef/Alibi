# frozen_string_literal: true

module Alibi
  class CanonicalForm
    class Unicode
      def initialize(text)
        @text = text
        freeze
      end

      def to_s
        unless @text.encoding == Encoding::UTF_8 && @text.valid_encoding?
          raise(Error, "can't write text that isn't UTF-8")
        end

        @text
      end
    end
  end
end
