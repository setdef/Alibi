# frozen_string_literal: true

module Alibi
  class AlibiFile
    class Argument
      def initialize(node, children)
        @node = node
        @children = children
        freeze
      end

      def string
        one("one string argument and nothing else") { |entry| entry.value.as_string if childless? }
      end

      def integer
        one("one integer argument and nothing else") { |entry| entry.value.as_integer if childless? }
      end

      def path
        one("one string argument, the path of a file, and nothing else but its children") do |entry|
          entry.value.as_string
        end
      end

      private def childless?
        @children.empty?
      end

      private def one(wanted)
        entry = lone
        (entry && yield(entry)) || raise(Error, "give the `#{@node.name.value}` node #{wanted}")
      end

      private def lone
        entries = @node.entries
        entry = entries.first
        entry if entries.size == 1 && !entry.name && [@node.ty, entry.ty].none?
      end
    end
  end
end
