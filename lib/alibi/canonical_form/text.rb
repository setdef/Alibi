# frozen_string_literal: true

module Alibi
  class CanonicalForm
    class Text
      BLANK = /\A[\u0009\u0020\u00A0\u1680\u2000-\u200A\u202F\u205F\u3000]+\z/
      private_constant(:BLANK)

      def initialize(text)
        @text = Unicode.new(text).to_s
        # Only LF separates lines here, since a CR has to stay in its line to be escaped. The added LF keeps an empty
        # last line in the split.
        @lines = "#{@text}\n".split("\n", -1).first(@text.count("\n") + 1)
        # In a raw string, KDL reads a line of only whitespace as an empty one, and ferro-kdl 0.8.2 refuses a text
        # that is one quote.
        @raw = !Escaping.new(@text).unsafe? && @lines.none?(BLANK) && @text != '"'
        freeze
      end

      def written(indent)
        inner = indent + STEP
        fence = @raw ? Hashes.new(@text, '"""').to_s : ""
        "#{fence}\"\"\"\n#{body(inner)}#{inner}\"\"\"#{fence}"
      end

      private def body(inner)
        @lines.sum("") { |line| line.empty? ? "\n" : "#{inner}#{shown(line)}\n" }
      end

      private def shown(line)
        return line if @raw

        return Escaping.new(line, special: /./).to_s if BLANK.match?(line)

        Escaping.new(line).to_s
      end
    end
  end
end
