# frozen_string_literal: true

module Alibi
  class AlibiFile
    class Argument
      def initialize(node)
        @node = node
        freeze
      end

      def string
        one("one string argument and nothing else") { |value| value if value.is_a?(::String) && childless? }
      end

      def integer
        one("one integer argument and nothing else") { |value| value if value.is_a?(::Integer) && childless? }
      end

      def path
        one("one string argument, the path of a file, and nothing else but its children") do |value|
          value if value.is_a?(::String)
        end
      end

      private def childless?
        @node.children.empty?
      end

      private def one(wanted)
        yield(lone&.value) || raise(Error, "give the `#{@node.name}` node #{wanted}")
      end

      private def lone
        arguments = @node.arguments
        argument = arguments.first
        argument if argument && arguments.size == 1 && @node.properties.empty? && [@node.type, argument.type].none?
      end
    end
  end
end
