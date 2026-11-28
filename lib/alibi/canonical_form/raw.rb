# frozen_string_literal: true

module Alibi
  class CanonicalForm
    class Raw
      def initialize(text)
        @text = Unicode.new(text).to_s
        freeze
      end

      def written(indent)
        return Text.new(@text).written(indent) unless one_line?

        hashes = Hashes.new(@text, '"')
        "#{hashes}\"#{@text}\"#{hashes}"
      end

      private def one_line?
        # The text and its closing quote after the opening `#"` must not begin with two more quotes: `#"""` is the start
        # of a multi-line string, whatever the number of hashes.
        !@text.include?("\n") && !Escaping.new(@text).unsafe? && !"#{@text}\"".start_with?('""')
      end
    end
  end
end
