# frozen_string_literal: true

module Alibi
  class Braces
    class Groups
      TOKEN = /\\.|[{,}]/m
      STEPS = { "{": :open, ",": :alternative, "}": :group }.freeze
      private_constant(:TOKEN, :STEPS)

      def initialize(text)
        @text = text
        # Each open group has a sum, the globs of the alternatives it has closed, and a product, the globs of the
        # alternative it is in. The first of each is the glob itself, outside any group.
        @sums = [0]
        @products = [1]
      end

      def globs
        steps.each { |step| public_send(step) }
        @products.first || 1
      end

      def open
        @sums.push(0)
        @products.push(1)
      end

      def alternative
        return unless inside?

        @sums.push((@sums.pop || 0) + (@products.pop || 1))
        @products.push(1)
      end

      def group
        return unless inside?

        alternative
        total = @sums.pop || 0
        @products.pop
        @products[-1] = (@products.last || 1) * total
      end

      private def steps
        tokens = @text.scan(TOKEN) #: Array[String]
        tokens.filter_map { |token| STEPS[token.to_sym] }
      end

      private def inside?
        @sums.size > 1
      end
    end
  end
end
