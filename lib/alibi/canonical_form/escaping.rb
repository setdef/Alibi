# frozen_string_literal: true

module Alibi
  class CanonicalForm
    class Escaping
      UNSAFE = /[\u0000-\u0008\u000B-\u001F\u007F\u0085\u200E\u200F\u2028-\u202E\u2066-\u2069\uFEFF]/
      private_constant(:UNSAFE)
      SPECIAL = /[\\"\n]|#{UNSAFE}/
      private_constant(:SPECIAL)

      def initialize(text, special: SPECIAL)
        @text = Unicode.new(text).to_s
        @special = special
        freeze
      end

      def unsafe?
        @text.match?(UNSAFE)
      end

      def to_s
        # UNSAFE holds what KDL 2 forbids anywhere in a document (U+0000 to U+0008, U+000E to U+001F, U+007F, U+200E,
        # U+200F, U+202A to U+202E, U+2066 to U+2069, and U+FEFF) and what it reads as a line break other than LF
        # (U+000B, U+000C, U+000D, U+0085, U+2028, and U+2029). ferro-kdl 0.1.3 reads U+007F as text, and the writer
        # escapes it anyway, as another reader of KDL may follow the specification.
        @text.gsub(@special) { |character| escape(character) }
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
