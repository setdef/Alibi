# frozen_string_literal: true

module Alibi
  class AlibiFile
    class Parser
      def initialize(source)
        @source = source
        @nodes = Nodes.new(KdlReader.new(source).nodes.map { |node| Node.new(node) })
      end

      def alibi_file
        format = FormatVersion.new(@nodes, @source).format
        format.vet(@nodes)
        alibi_file = built(format.alibis(@nodes))
        format.check(@nodes, alibi_file)
        alibi_file
      end

      private def built(alibis)
        glob = Glob.new(@nodes.string(:files))
        AlibiFile.new(glob:, pattern: Pattern.new(@nodes.string(:pattern)), alibis:, about: @nodes.string(:about))
      end
    end
  end
end
