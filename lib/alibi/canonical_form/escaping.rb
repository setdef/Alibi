# frozen_string_literal: true

module Alibi
  class CanonicalForm
    class Escaping
      UNSAFE = /[\u0000-\u0008\u000B-\u001F\u007F\u0085\u200E\u200F\u2028-\u202E\u2066-\u2069\uFEFF]/
      private_constant(:UNSAFE)
      SPECIAL = /[\\"\n]|#{UNSAFE}/
      private_constant(:SPECIAL)

      def initialize(text)
        @text = text.dup.force_encoding(Encoding::UTF_8)
        raise(Error, "can't write text that isn't UTF-8") unless @text.valid_encoding?

        freeze
      end

      def to_s
        # UNSAFE holds what the kdl gem's tokenizer refuses anywhere in a document (U+0000 to U+0008, U+000E to U+001F,
        # U+007F, U+200E, U+200F, U+202A to U+202E, U+2066 to U+2069, and U+FEFF) and what it reads as a line break
        # other than LF (U+000B, U+000C, U+000D, U+0085, U+2028, and U+2029), checked at 2.2.0.
        @text.gsub(SPECIAL) { |character| escape(character) }
      end

      private def escape(character)
        case character
        when "\\" then "\\\\"
        when "\"" then "\\\""
        when "\n" then "\\n"
        else format("\\u{%X}", character.ord)
        end
      end
    end
  end
end
