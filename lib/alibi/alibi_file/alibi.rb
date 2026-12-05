# frozen_string_literal: true

module Alibi
  class AlibiFile
    class Alibi
      def initialize(path:, snippet:, answers:, occurrence: nil)
        @path = path
        @snippet = snippet
        @answers = answers
        @occurrence = occurrence
        freeze
        problem = Refusal.new(path:, answers:, occurrence:).message
        raise(Error, "#{self} #{problem}") if problem
      end

      def wanted
        [@path, @snippet]
      end

      def beside?(other)
        other.for?(@path)
      end

      def for?(path)
        @path == path
      end

      def reasoned
        [reason, self]
      end

      def id
        Id.new(path: @path, snippet: @snippet, occurrence: @occurrence)
      end

      def amending(id, answers)
        return self unless id.eql?(self.id)

        Alibi.new(path: @path, snippet: @snippet, answers:, occurrence: @occurrence)
      end

      def values(ids)
        texts = { id: ids.name(id), snippet: @snippet.as_copied, **@answers }
        [@path, NodeValues.new(texts, { occurrence: @occurrence })]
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
        Claim.new(called(ids), @path, @snippet, @occurrence).on(files.at(@path), excuses.for(ids.name(id), id))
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
    end
  end
end
