# frozen_string_literal: true

module Alibi
  class Walk
    def initialize(name, excusing, steps = [])
      @name = name
      @excusing = excusing
      @steps = steps
      freeze
    end

    def through(matches, &)
      walk = self #: Walk
      matches.each { |match, left| walk = walk.step(match, left, &) }
      walk
    end

    def step(match, left)
      yield(match, left, self)
    rescue EditorStopped => e
      raise(e.in_walk(match.address, kept))
    end

    def adding
      Walk.new(@name, yield(@excusing), [*@steps, true])
    end

    def leaving
      Walk.new(@name, @excusing, [*@steps, false])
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
