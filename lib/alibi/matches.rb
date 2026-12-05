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

    def alibis_at(address)
      # Two matches never start at one address, so this is the alibis of one match, or none when no match is there.
      at = @matches.select { |match| match.address == address }
      at.flat_map { |match| alibis_of(match) }
    end

    def without_alibi
      unexcused.size
    end

    def unexcused
      @matches.reject { |match| @excused.key?(match) }
    end
  end
end
