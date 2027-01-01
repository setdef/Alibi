# frozen_string_literal: true

module Alibi
  class Glob
    class Braces
      FIRST = /\A(?<before>(?:\\.|\\\z|[^\\{])*+)(?:(?<pair>\{(?:\\.|[^\\{}]|\g<pair>)*+\})(?<after>.*))?\z/m
      CHOICE = /(?<choice>(?:\\.|[^\\{},]|(?<pair>\{(?:\\.|[^\\{}]|\g<pair>)*+\}))*+),/m
      private_constant(:FIRST, :CHOICE)

      def initialize(text)
        @text = text
        freeze
      end

      def expansions
        before, pair, after = FIRST.match(@text)&.values_at(:before, :pair, :after)
        return [before && @text].compact unless pair

        "#{pair[1...-1]},".scan(CHOICE).flat_map { |choice, _| Braces.new("#{before}#{choice}#{after}").expansions }
      end
    end
  end
end
