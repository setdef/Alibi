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

      def id
        Id.new(path: @path, snippet: @snippet, occurrence: @occurrence)
      end

      def listing(ids)
        snippet = @snippet.text.split("\n", -1).map { |line| "  #{line}" }
        ["alibi #{ids.name(id)} #{@path}", *snippet, "  reason:", *@reason.lines.map { |line| "  #{line}" }]
      end

      def located(ids)
        "#{called(ids)} in #{@path}"
      end

      def claim(files, excuses, ids)
        Claim.new(called(ids), @path, @snippet, @occurrence).on(files.at(@path), excuses)
      end

      def to_s
        called(Ids.new([id]))
      end

      private def called(ids)
        "the alibi #{ids.name(id)} for #{@snippet}"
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
