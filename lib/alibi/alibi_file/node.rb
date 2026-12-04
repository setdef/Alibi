# frozen_string_literal: true

module Alibi
  class AlibiFile
    class Node
      def initialize(node)
        @node = node
        @children = node.children&.nodes || []
        @argument = Argument.new(node, @children)
        freeze
      end

      def named?(name)
        @node.name.value == name.name
      end

      def known(names, owner)
        name = @node.name.value
        return if names.key?(name.to_sym)

        allowed = Series.new(names.keys.map { |known| "`#{known}`" })
        raise(Error, "unknown node `#{name}`: #{owner} has only #{allowed}")
      end

      def string_if_named(name)
        string if named?(name)
      end

      def integer_if_named(name)
        integer if named?(name)
      end

      def string
        @argument.string
      end

      def integer
        @argument.integer
      end

      def path
        @argument.path
      end

      def children
        Nodes.new(@children.map { |child| Node.new(child) })
      end
    end
  end
end
