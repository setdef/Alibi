# frozen_string_literal: true

module Alibi
  class Format
    class Copy
      def initialize(name, kind, holds)
        @name = name
        @node = RequiredText.new(name, kind, holds)
        freeze
      end

      def to_sym
        @node.to_sym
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

        raise(Error, "its `#{@name}` is #{stored.inspect}, where Alibi writes #{written.inspect}: #{CHANGED}")
      end
    end
  end
end
