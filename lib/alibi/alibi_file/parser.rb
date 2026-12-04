# frozen_string_literal: true

module Alibi
  class AlibiFile
    class Parser
      def initialize(source)
        @nodes = Nodes.new(KdlReader.new(source).nodes.map { |node| Node.new(node) })
      end

      def alibi_file
        format = Formats.by_hand
        format.vet(@nodes)
        glob = Glob.new(@nodes.string(:files))
        AlibiFile.new(glob:, pattern: Pattern.new(@nodes.string(:pattern)), alibis: format.alibis(@nodes))
      end
    end
  end
end
