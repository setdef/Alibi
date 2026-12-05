# frozen_string_literal: true

module Alibi
  class Format
    class RequiredText
      def initialize(name, kind, holds)
        @name = name
        @kind = kind
        @holds = holds
        freeze
      end

      def to_sym
        @name
      end

      def vet(nodes)
        nodes.once(@name, @holds)
      end

      def node(values)
        text = values.text(@name) || raise(Error, "no `#{@name}` to write: it holds #{@holds}")
        CanonicalForm::Node.new(@name.to_s, [@kind.new(text)])
      end

      def check(_nodes, _values); end
    end
  end
end
