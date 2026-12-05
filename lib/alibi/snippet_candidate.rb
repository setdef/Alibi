# frozen_string_literal: true

module Alibi
  class SnippetCandidate
    def initialize(texts, lines, turn = 0)
      @texts = texts
      @lines = lines
      @turn = turn
      freeze
    end

    def wider
      first = @lines.begin
      last = @lines.end
      SnippetCandidate.new(@texts, after? ? first..(@texts.after(last)) : (@texts.before(first))..last, @turn + 1)
    end

    def unique_in(index)
      # Each step takes in a line, so the steps are at most the lines of the file.
      once?(index) ? self : wider.unique_in(index)
    end

    def once?(index)
      return true if @lines == (1..(@texts.count))

      text = @texts.text(@lines)
      !text.empty? && index.places(Snippet.new(text)).one?
    end

    def snippet
      Snippet.new(@texts.text(@lines))
    end

    def holds?(match)
      match.within?(@lines)
    end

    private def after?
      # The lines after a match come first, since they are most often the code that the match applies to.
      @lines.begin <= 1 || (@turn.even? && @lines.end < @texts.count)
    end
  end
end
