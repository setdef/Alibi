# frozen_string_literal: true

module Alibi
  class AlibiFile
    class Nodes
      def initialize(nodes)
        @nodes = nodes
        freeze
      end

      def known(names)
        @nodes.each { |node| node.known(names) }
      end

      def once(name, hint)
        case @nodes.count { |node| node.named?(name) }
        when 0 then raise(Error, "no `#{name}` node: add one, with #{hint}")
        when 1 then nil
        else raise(Error, "more than one `#{name}` node: keep one")
        end
      end

      def string(name)
        strings = @nodes.filter_map { |node| node.string_if_named(name) }
        strings.first
      end
    end
  end
end
