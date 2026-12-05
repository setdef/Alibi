# frozen_string_literal: true

module Alibi
  class AlibiFile
    class AlibiNodes
      def initialize(nodes, format)
        @read = nodes.to_h do |kdl|
          node = AlibiNode.new(kdl, format)
          [node.alibi, node]
        end
        freeze
      end

      def alibis
        @read.keys
      end

      def checked(alibi_file)
        @read.each { |alibi, node| node.check(alibi_file.values_of(alibi)) }
        alibi_file
      end
    end
  end
end
