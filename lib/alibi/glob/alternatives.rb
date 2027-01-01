# frozen_string_literal: true

module Alibi
  class Glob
    class Alternatives
      def initialize(text)
        braces = Braces.new(text)
        texts = braces.alternatives
        excess = braces.excess(texts.size)
        raise(Fault.new("the glob #{text.inspect} #{excess}", remedy: "write a glob with fewer")) if excess

        texts.each { |alternative| DoubleStars.new(alternative).refuse_in(text) }
        @alternatives = texts.map { |alternative| Alternative.new(alternative) }
        freeze
      end

      def select(paths)
        paths.select { |path| match?(path) }
      end

      def enters?(folder)
        @alternatives.any? { |alternative| alternative.enters?(folder) }
      end

      private def match?(path)
        @alternatives.any? { |alternative| alternative.match?(path) }
      end
    end
  end
end
