# frozen_string_literal: true

module Alibi
  class CanonicalForm
    class Text
      BLANK = /\A[\u0009\u0020\u00A0\u1680\u2000-\u200A\u202F\u205F\u3000]+\z/
      private_constant(:BLANK)

      def initialize(text)
        @text = Unicode.new(text).to_s
        # Split on LF alone, so that a CR stays in its line. The LF added at the end only makes split keep the empty
        # last line of a text that a line break ends.
        @lines = "#{@text}\n".split("\n", -1).first(@text.count("\n") + 1)
        # A raw string can't hold a line of only whitespace: the tokenizer reads such a line as an empty one. Nor can a
        # multi-line raw string have one line, a lone quote: ferro-kdl 0.1.3 refuses it as a single-line raw string that
        # looks like a multi-line one.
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
