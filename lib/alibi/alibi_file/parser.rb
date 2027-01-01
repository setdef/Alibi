# frozen_string_literal: true

module Alibi
  class AlibiFile
    class Parser
      def initialize(source, name)
        @source = source
        @name = name
        @nodes = Nodes.new(KdlReader.new(source).nodes.map { |node| Node.new(node) })
      end

      def alibi_file
        format = FormatVersion.new(@nodes, @source, @name).format
        format.vet(@nodes)
        alibi_nodes = format.alibi_nodes(@nodes)
        # The length of each ID depends on every other alibi, so no `id` can be checked before all of them are read.
        alibi_nodes.checked(built(alibi_nodes.alibis))
      end

      private def built(alibis)
        glob = Glob.new(@nodes.string(:files))
        AlibiFile.new(glob:, pattern: Pattern.new(@nodes.string(:pattern)), alibis:, about: @nodes.string(:about))
      end
    end
  end
end
