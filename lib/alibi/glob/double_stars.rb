# frozen_string_literal: true

module Alibi
  class Glob
    class DoubleStars
      FACT = "leaves out the files in deeper folders, since `**` matches any number of folders only as a whole name " \
        "with a `/` after it"
      EXAMPLE = 'write `**/` where folders go and `*` for part of a name, as in "lib/**/a*.rb"'
      private_constant(:FACT, :EXAMPLE)

      def initialize(text)
        @text = text
        @segments = text.lines("/").map { |segment| Segment.new(segment) }
        freeze
      end

      def refuse_in(glob)
        return if @segments.none?(&:shallow?)

        raise(Fault.new("the glob #{glob.inspect} #{FACT}", remedy:))
      end

      private def remedy
        deepened = @segments.map(&:deepened)
        return EXAMPLE unless deepened.all?

        "write #{deepened.join.inspect} in place of #{@text.inspect}"
      end
    end
  end
end
