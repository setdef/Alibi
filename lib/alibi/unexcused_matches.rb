# frozen_string_literal: true

module Alibi
  class UnexcusedMatches
    def initialize(matches)
      @matches = matches
      freeze
    end

    def none?
      @matches.empty?
    end

    def map
      @matches.each_with_index.map { |match, index| yield(match, @matches.size - index) }
    end

    def refusal(name, cause)
      Unwalkable.new(name, @matches.size, @matches.first.address, cause)
    end
  end
end
