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
        # KDL 2 forbids a one-line raw string that opens with `#"""`, though ferro-kdl 0.8.2 reads some of them.
        !@text.include?("\n") && !Escaping.new(@text).unsafe? && !"#{@text}\"".start_with?('""')
      end
    end
  end
end
