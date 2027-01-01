# frozen_string_literal: true

module Alibi
  class Glob
    class Braces
      FIRST = /\A(?<before>(?:\\.|\\\z|[^\\{])*+)(?:(?<pair>\{(?:\\.|[^\\{}]|\g<pair>)*+\})(?<after>.*))?\z/m
      CHOICE = /(?<choice>(?:\\.|[^\\{},]|(?<pair>\{(?:\\.|[^\\{}]|\g<pair>)*+\}))*+),/m
      LIMIT = 1000
      OPENINGS = 100
      private_constant(:FIRST, :CHOICE, :LIMIT, :OPENINGS)

      def self.round(texts)
        texts.lazy
          .flat_map { |text| Braces.new(text).first_pair_opened }
          .first(LIMIT + 1)
      end

      def initialize(text)
        @text = text
        freeze
      end

      def alternatives
        # Ruby has no public method for this, and each alternative opens skipped folders by itself.
        texts = [@text]
        # Not recursion, since a glob can hold more pairs than Ruby's stack has room for.
        loop do
          opened = Braces.round(texts)
          return opened if opened == texts || opened.size > LIMIT

          texts = opened
        end
      end

      def excess(count)
        # Each pair of braces multiplies the alternatives, so without a limit a short glob could hang Alibi.
        return "has more than #{OPENINGS} `{`" if deep?

        "has braces that stand for more than #{LIMIT} alternatives" if count > LIMIT
      end

      def first_pair_opened
        return [] if deep?

        # FIRST is possessive, or a brace that nothing closes would make it backtrack.
        before, pair, after = FIRST.match(@text)&.values_at(:before, :pair, :after)
        return [before && @text].compact unless pair

        "#{pair[1...-1]},".scan(CHOICE).lazy
          .map { |choice, _| "#{before}#{choice}#{after}" }
          .first(LIMIT + 1)
      end

      private def deep?
        @text.count("{") > OPENINGS
      end
    end
  end
end
