# frozen_string_literal: true

module Alibi
  class Format
    class OptionalNumber
      def initialize(name, hint)
        @name = name
        @hint = hint
        freeze
      end

      def pair
        [@name, @hint]
      end

      def vet(nodes)
        nodes.at_most_once(@name)
      end

      def node(values)
        number = values.number(@name)
        CanonicalForm::Node.new(@name.to_s, [CanonicalForm::Number.new(number)]) if number
      end

      def check(_nodes, _values); end
    end
  end
end
