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
        # How many digits an ID needs depends on every alibi, so the copies wait for the built file.
        alibi_nodes.checked(built(alibi_nodes.alibis))
      end

      private def built(alibis)
        glob = Glob.new(@nodes.string(:files))
        AlibiFile.new(glob:, pattern: Pattern.new(@nodes.string(:pattern)), alibis:, about: @nodes.string(:about))
      end
    end
  end
end
