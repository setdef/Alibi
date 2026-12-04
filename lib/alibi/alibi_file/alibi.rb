# frozen_string_literal: true

module Alibi
  class AlibiFile
    class Alibi
      BLANK = "has a blank reason: say why its match is necessary here, for a reader who wasn't there"
      private_constant(:BLANK)

      def initialize(path:, snippet:, reason:, occurrence: nil)
        @path = path
        @snippet = snippet
        @reason = Reason.new(reason)
        @occurrence = occurrence
        freeze
        problem = refusal
        raise(Error, "#{self} #{problem}") if problem
      end

      def wanted
        [@path, @snippet]
      end

      def reasoned
        [@reason, self]
      end

      def located
        "#{self} in #{@path}"
      end

      def claim(files, excuses)
        Claim.new(to_s, @path, @occurrence).on(files.at(@path), @snippet, excuses)
      end

      def to_s
        "the alibi for #{@snippet}"
      end

      private def refusal
        path = ProjectPath.new(@path).refusal
        return "has the path #{@path.inspect}, which #{path}" if path
        return BLANK if @reason.blank?

        "has occurrence #{@occurrence}: count the matches in its snippet from 1" if @occurrence&.<(1)
      end
    end
  end
end
