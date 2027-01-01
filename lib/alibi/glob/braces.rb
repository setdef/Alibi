# frozen_string_literal: true

module Alibi
  class Glob
    class Braces
      FIRST = /\A(?<before>(?:\\.|\\\z|[^\\{])*+)(?:(?<pair>\{(?:\\.|[^\\{}]|\g<pair>)*+\})(?<after>.*))?\z/m
      CHOICE = /(?<choice>(?:\\.|[^\\{},]|(?<pair>\{(?:\\.|[^\\{}]|\g<pair>)*+\}))*+),/m
      LIMIT = 1000
      OPENINGS = 100
      private_constant(:FIRST, :CHOICE)
      public_constant(:LIMIT, :OPENINGS)

      def self.round(patterns)
        # Lazy, so that a round builds no more than it takes to pass the limit.
        patterns.lazy
          .flat_map { |pattern| Braces.new(pattern).first_pair_opened }
          .first(LIMIT + 1)
      end

      def initialize(text)
        @text = text
        freeze
      end

      def expansions
        patterns = [@text]
        # Rounds, since a glob may hold more pairs than Ruby's stack has room to recurse into.
        loop do
          opened = Braces.round(patterns)
          return opened if opened == patterns || opened.size > LIMIT

          patterns = opened
        end
      end

      def crowded?(patterns)
        deep? || patterns > LIMIT
      end

      def first_pair_opened
        return [] if deep?

        before, pair, after = FIRST.match(@text)&.values_at(:before, :pair, :after)
        return [before && @text].compact unless pair

        "#{pair[1...-1]},".scan(CHOICE).lazy
          .map { |choice, _| "#{before}#{choice}#{after}" }
          .first(LIMIT + 1)
      end

      private def deep?
        # Each round takes longer the deeper the braces nest, so they are counted before any.
        @text.count("{") > OPENINGS
      end
    end
  end
end
