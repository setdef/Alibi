# frozen_string_literal: true

module Alibi
  class AlibiFile
    class Alibi
      BLANK = "has a blank reason: say why its match is necessary here, for a reader who wasn't there"
      private_constant(:BLANK)

      def initialize(path:, snippet:, answers:, occurrence: nil)
        @path = path
        @snippet = snippet
        @answers = answers
        @occurrence = occurrence
        freeze
        problem = refusal
        raise(Error, "#{self} #{problem}") if problem
      end

      def wanted
        [@path, @snippet]
      end

      def reasoned
        [reason, self]
      end

      def id
        Id.new(path: @path, snippet: @snippet, occurrence: @occurrence)
      end

      def values(ids)
        texts = { id: ids.name(id), snippet: @snippet.as_copied, **@answers }
        [@path, Values.new(texts, { occurrence: @occurrence })]
      end

      def listed(ids)
        [
          ids.name(id),
          @path,
          @snippet.text.split("\n", -1),
          @answers.map { |question, text| [question.to_s, text.each_line(chomp: true).to_a] },
        ]
      end

      def located(ids)
        "#{called(ids)} in #{@path}"
      end

      def claim(files, excuses, ids)
        Claim.new(called(ids), @path, @snippet, @occurrence).on(files.at(@path), excuses.for(ids.name(id)))
      end

      def to_s
        called(Ids.new([id]))
      end

      private def reason
        Reason.new(@answers[:reason])
      end

      private def called(ids)
        "the alibi #{ids.name(id)} for #{@snippet}"
      end

      private def refusal
        path = ProjectPath.new(@path).refusal
        return "has the path #{@path.inspect}, which #{path}" if path
        return BLANK if reason.blank?

        "has occurrence #{@occurrence}: count the matches in its snippet from 1" if @occurrence&.<(1)
      end
    end
  end
end
