# frozen_string_literal: true

module Alibi
  class Verdict
    include Enumerable

    def initialize(paths:, matches:, excused: {}, failures: [], stale: Set.new)
      @paths = paths
      @stale = stale
      @matches = Matches.new(matches, excused)
      @failures = failures
      freeze
    end

    def each(&)
      [*unexcused, *@failures].each(&)
    end

    def files_checked
      @paths.size
    end

    def matches_found
      @matches.size
    end

    def matches_failed
      unexcused.size
    end

    def alibis_failed
      @failures.size
    end

    def matches_without_alibi
      @matches.without_alibi
    end

    def unexcused_matches
      @matches.unexcused
    end

    def starting_on(line)
      @matches.starting_on(line)
    end

    def alibis_of(match)
      @matches.alibis_of(match)
    end

    def alibis_at(address)
      @matches.alibis_at(address)
    end

    def stale
      @stale.dup
    end

    def passed?
      unexcused.empty? && @failures.empty?
    end

    private def unexcused
      @matches.failures
    end
  end
end
