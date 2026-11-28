# frozen_string_literal: true

require "kdl"

module Alibi
  class AlibiFile
    class Parser
      NODES = { files: "the glob of the files to check", pattern: "a regexp" }.freeze
      private_constant(:NODES)
      ALLOWED = NODES.merge(alibi: "an alibi").freeze
      private_constant(:ALLOWED)

      def initialize(source)
        text = source.dup.force_encoding(Encoding::UTF_8)
        raise(Error, "the alibi file isn't UTF-8 text") unless text.valid_encoding?

        # Without a version, the kdl gem reads a document it can't parse as
        # KDL 2 as KDL 1. Without parse_types: false, it turns an annotated
        # value into an object of the annotation's type.
        @nodes = Nodes.new(KDL.parse(text, version: 2, parse_types: false).nodes.map { |node| Node.new(node) })
      rescue KDL::Error => e
        raise(Error, e.message)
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
