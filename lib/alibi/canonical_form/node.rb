# frozen_string_literal: true

module Alibi
  class CanonicalForm
    class Node
      def initialize(name, arguments, children = [])
        @name = name
        @arguments = arguments
        @children = children
        freeze
      end

      def written(indent)
        line = [@name, *@arguments.map { |argument| argument.written(indent) }].join(" ")
        return "#{indent}#{line}\n" if @children.empty?

        "#{indent}#{line} {\n#{@children.sum('') { |child| child.written(indent + STEP) }}#{indent}}\n"
      end
    end
  end
end
