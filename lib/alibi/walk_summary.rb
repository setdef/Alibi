# frozen_string_literal: true

module Alibi
  class WalkSummary
    def initialize(name, steps)
      @name = name
      @written = steps.count(true)
      @left = steps.count(false)
      freeze
    end

    def to_s
      "#{outcome}; to check it, run alibi #{FileWord.new(@name)}"
    end

    private def outcome
      wrote = @written.zero? ? "wrote no alibi" : "wrote #{Count.new(@written, 'alibi', 'alibis')}"
      return wrote if @left.zero?

      "#{wrote} and left #{Count.new(@left, 'match', 'matches')} for a fix of the code"
    end
  end
end
