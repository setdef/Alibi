# frozen_string_literal: true

module Alibi
  class AlibiFile
    class AlibiNode
      def initialize(node, format)
        @node = node
        @children = node.children
        @format = format
        freeze
      end

      def alibi
        path = @node.path
        # An error in the node's own parts names the node by its path, since an
        # alibi that Alibi can't read has no snippet to name it by.
        snippet, answers, occurrence = named_by(path) { read }
        Alibi.new(path:, snippet:, answers:, occurrence:)
      end

      def check(values)
        named_by(@node.path) { @format.check(@children, values) }
      end

      private def read
        @format.vet(@children, "an `alibi` node")
        [Snippet.new(@children.string(:snippet)), answers, @children.integer(:occurrence)]
      end

      private def answers
        # In the order of the questions, which a file written by hand has only the last of.
        questions = %i[tried evidence unfixable reason]
        answered = questions.to_h { |question| [question, @children.string(question)] }
        answered.compact
      end

      private def named_by(path)
        yield
      rescue Error => e
        raise(Error, "alibi #{path.inspect}: #{e.message}")
      end
    end
  end
end
