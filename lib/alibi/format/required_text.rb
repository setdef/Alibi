# frozen_string_literal: true

module Alibi
  class Format
    class RequiredText
      def initialize(name, kind, hint)
        @name = name
        @kind = kind
        @hint = hint
        freeze
      end

      def pair
        [@name, @hint]
      end

      def vet(nodes)
        nodes.once(@name, @hint)
      end

      def node(values)
        text = values.text(@name) || raise(Error, "no `#{@name}` to write: it holds #{@hint}")
        CanonicalForm::Node.new(@name.to_s, [@kind.new(text)])
      end

      def check(_nodes, _values); end
    end
  end
end
