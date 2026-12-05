# frozen_string_literal: true

module Alibi
  class WalkSummary
    def initialize(name, excusing, steps = [])
      @name = name
      @excusing = excusing
      @steps = steps
      freeze
    end

    def through(matches, &)
      summary = self #: WalkSummary
      matches.each { |match, left| summary = summary.step(match, left, &) }
      summary
    end

    def step(match, left)
      wrote, following = yield(match, left, @excusing)
      WalkSummary.new(@name, following, [*@steps, wrote])
    rescue EditorStopped => e
      raise(e.in_walk(match.address, kept))
    end

    def to_s
      "#{outcome}; to check it, run alibi #{FileWord.new(@name)}"
    end

    private def outcome
      wrote = written.zero? ? "wrote no alibi" : "wrote #{Count.new(written, 'alibi', 'alibis')}"
      left = @steps.count(false)
      return wrote if left.zero?

      "#{wrote} and left #{Count.new(left, 'match', 'matches')} for a fix of the code"
    end

    private def kept
      return "this walk had added no alibi before it" if written.zero?

      "#{@name} keeps the #{Count.new(written, 'alibi', 'alibis')} that this walk added before it"
    end

    private def written
      @steps.count(true)
    end
  end
end
