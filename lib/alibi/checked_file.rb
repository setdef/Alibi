# frozen_string_literal: true

module Alibi
  class CheckedFile
    def initialize(places, matches)
      @places = places
      @matches = matches
      freeze
    end

    def places(snippet)
      @places[snippet]
    end

    def matches_within(lines)
      starting = @matches[first_starting_on(lines.begin)...first_starting_on(lines.end + 1)] #: Array[Match]
      starting.select { |match| match.within?(lines) }
    end

    private def first_starting_on(line)
      @matches.bsearch_index { |match| !match.starts_before?(line) } || @matches.size
    end
  end
end
