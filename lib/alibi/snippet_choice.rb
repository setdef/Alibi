# frozen_string_literal: true

module Alibi
  class SnippetChoice
    def initialize(file, match, matches)
      @match = match
      @matches = matches
      texts = LineTexts.new(file.line_texts)
      @chosen = SnippetCandidate.new(texts, texts.closed(match.span)).unique_in(file.snippet_index)
      freeze
    end

    def snippet
      @chosen.snippet
    end

    def alibi(answers)
      @match.alibi(snippet, answers, occurrence)
    end

    def occurrence
      held = @matches.select { |match| @chosen.holds?(match) }
      # By address, since the matches may come from another run of the pattern.
      before = held.take_while { |match| match.address != @match.address }
      before.size + 1 if held.size > 1
    end
  end
end
