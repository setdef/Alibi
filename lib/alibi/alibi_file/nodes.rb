# frozen_string_literal: true

module Alibi
  class AlibiFile
    class Nodes
      def initialize(nodes)
        @nodes = nodes
        freeze
      end

      def known(names, owner)
        @nodes.each { |node| node.known(names, owner) }
      end

      def once(name, holds)
        case @nodes.count { |node| node.named?(name) }
        when 0 then raise(Error, "no `#{name}` node: add one, with #{holds}")
        when 1 then nil
        else more_than_one(name)
        end
      end

      def at_most_once(name)
        more_than_one(name) if @nodes.count { |node| node.named?(name) } > 1
      end

      def string(name)
        strings = @nodes.filter_map { |node| node.string_if_named(name) }
        strings.first
      end

      def integer(name)
        integers = @nodes.filter_map { |node| node.integer_if_named(name) }
        integers.first
      end

      def named(name)
        @nodes.select { |node| node.named?(name) }
      end

      private def more_than_one(name)
        raise(Error, "more than one `#{name}` node: keep one")
      end
    end
  end
end
