# frozen_string_literal: true

module Alibi
  class Glob
    class Segment
      LITERAL = /\\.|\[[^\]]*\]/m
      LEADING = /\A\*\*(?<rest>[^*].*)?\z/m
      private_constant(:LITERAL, :LEADING)

      def initialize(text)
        @text = text
        freeze
      end

      def shallow?
        @text != "**/" && @text.gsub(LITERAL, "x").include?("**")
      end

      def deepened
        return @text unless shallow?

        leading = LEADING.match(@text)
        return unless leading

        rest = leading[:rest].to_s
        "**/*#{rest}" unless Segment.new(rest).shallow?
      end
    end
  end
end
