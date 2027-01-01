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
        # UNSAFE is what KDL 2 forbids anywhere, and every line break it reads but LF. ferro-kdl 0.9.0 lets one
        # forbidden character through, U+007F, but another reader of KDL may not.
        @text.match?(UNSAFE)
      end

      def to_s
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
