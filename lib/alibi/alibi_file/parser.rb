# frozen_string_literal: true

module Alibi
  class AlibiFile
    class Parser
      NODES = { files: "the glob of the files to check", pattern: "a regexp" }.freeze
      private_constant(:NODES)
      ALLOWED = NODES.merge(alibi: "an alibi").freeze
      private_constant(:ALLOWED)

      def initialize(source)
        @nodes = Nodes.new(KdlReader.new(source).nodes.map { |node| Node.new(node) })
      end

      def alibi_file
        @nodes.known(ALLOWED, "an alibi file")
        NODES.each { |name, hint| @nodes.once(name, hint) }
        AlibiFile.new(glob: Glob.new(@nodes.string(:files)), pattern: Pattern.new(@nodes.string(:pattern)), alibis:)
      end

      private def alibis
        @nodes.named(:alibi).map { |node| AlibiNode.new(node).alibi }
      end
    end
  end
end
