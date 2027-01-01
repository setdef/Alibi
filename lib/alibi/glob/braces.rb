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
        # Lazy, so that a round builds no more than it takes to pass the limit.
        texts.lazy
          .flat_map { |text| Braces.new(text).first_pair_opened }
          .first(LIMIT + 1)
      end

      def initialize(text)
        @text = text
        freeze
      end

      def alternatives
        texts = [@text]
        # Rounds, since a glob may hold more pairs than Ruby's stack has room to recurse into.
        loop do
          opened = Braces.round(texts)
          return opened if opened == texts || opened.size > LIMIT

          texts = opened
        end
      end

      def excess(count)
        return "has more than #{OPENINGS} `{`" if deep?

        "has braces that stand for more than #{LIMIT} alternatives" if count > LIMIT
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
