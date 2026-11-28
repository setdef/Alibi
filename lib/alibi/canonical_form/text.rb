# frozen_string_literal: true

module Alibi
  class CanonicalForm
    class Text
      def initialize(text)
        @text = Unicode.new(text).to_s
        freeze
      end

      def written(indent)
        inner = indent + STEP
        hashes = Hashes.new(@text, '"""')
        "#{hashes}\"\"\"\n#{lines.sum('') { |line| line.empty? ? "\n" : "#{inner}#{line}\n" }}#{inner}\"\"\"#{hashes}"
      end

      private def lines
        "#{@text}\n".lines(chomp: true)
      end
    end
  end
end
