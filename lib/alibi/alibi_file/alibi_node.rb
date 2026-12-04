# frozen_string_literal: true

module Alibi
  class AlibiFile
    class AlibiNode
      REQUIRED = {
        snippet: "lines copied from the file that hold the match",
        reason: "why the match is necessary there",
      }.freeze
      OPTIONAL = { occurrence: "which of the matches in the snippet, counting from 1" }.freeze
      private_constant(:REQUIRED, :OPTIONAL)

      def initialize(node)
        @node = node
        @children = node.children
        freeze
      end

      def alibi
        path = @node.path
        # An error in the node's own parts names the node by its path, since an
        # alibi that Alibi can't read has no snippet to name it by.
        snippet, reason, occurrence = named_by(path) { read }
        Alibi.new(path:, snippet:, answers: { reason: }, occurrence:)
      end

      private def read
        @children.known(REQUIRED.merge(OPTIONAL), "an `alibi` node")
        REQUIRED.each { |name, hint| @children.once(name, hint) }
        @children.at_most_once(:occurrence)
        [Snippet.new(@children.string(:snippet)), @children.string(:reason), @children.integer(:occurrence)]
      end

      private def named_by(path)
        yield
      rescue Error => e
        raise(Error, "alibi #{path.inspect}: #{e.message}")
      end
    end
  end
end
