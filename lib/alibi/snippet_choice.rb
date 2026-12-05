# frozen_string_literal: true

module Alibi
  class SnippetChoice
    def initialize(file, match, matches)
      @match = match
      @matches = matches
      @chosen = SnippetCandidate.new(LineTexts.new(file.line_texts), match.span).unique_in(file.snippet_index)
      freeze
    end

    def snippet
      @chosen.snippet
    end

    def occurrence
      held = @matches.select { |match| @chosen.holds?(match) }
      # Only matches that share the snippet need a count, and the count is the one the check makes.
      before = held.take_while { |match| !match.equal?(@match) }
      before.size + 1 if held.size > 1
    end
  end
end
