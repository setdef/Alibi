# frozen_string_literal: true

module Alibi
  class Matches
    def initialize(matches, excused)
      @matches = matches
      @excused = excused
      freeze
    end

    def size
      @matches.size
    end

    def failures
      @matches.filter_map { |match| match.failure(@excused.fetch(match, [])) }
    end

    def starting_on(line)
      @matches.select { |match| match.starts_on?(line) }
    end

    def alibis_of(match)
      @excused.fetch(match, [])
    end

    def without_alibi
      @matches.count { |match| !@excused.key?(match) }
    end
  end
end
