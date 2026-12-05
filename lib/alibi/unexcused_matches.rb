# frozen_string_literal: true

module Alibi
  class UnexcusedMatches
    include Enumerable

    def initialize(matches)
      @matches = matches
      freeze
    end

    def none?
      @matches.empty?
    end

    def each
      @matches.each_with_index { |match, index| yield([match, @matches.size - index]) }
    end

    def refusal(name, cause)
      Unwalkable.new(name, @matches.size, @matches.first.address, cause)
    end
  end
end
