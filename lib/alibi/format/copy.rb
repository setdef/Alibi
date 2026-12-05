# frozen_string_literal: true

module Alibi
  class Format
    class Copy
      def initialize(name, kind, hint)
        @name = name
        @node = RequiredText.new(name, kind, hint)
        freeze
      end

      def pair
        @node.pair
      end

      def vet(nodes)
        @node.vet(nodes)
      end

      def node(values)
        @node.node(values)
      end

      def check(nodes, values)
        stored = nodes.string(@name)
        written = values.text(@name)
        return if stored == written

        raise(
          Error, "its `#{@name}` is #{stored.inspect}, where Alibi writes #{written.inspect}: #{SealedFormat::CHANGED}"
        )
      end
    end
  end
end
