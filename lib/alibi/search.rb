# frozen_string_literal: true

module Alibi
  class Search
    def initialize(snippet, numbers)
      @snippet = snippet
      @numbers = numbers
      @firsts = [] #: Array[Integer]
    end

    def size
      @numbers.size
    end

    def fingerprint
      RollingHash.new(@numbers).of(0, size)
    end

    def offer(lines, start)
      # Runs of lines that differ can share a hash, so each one is compared in full,
      # and the first two equal ones are all an ambiguous alibi's message needs.
      @firsts << start.succ if @firsts.size < 2 && lines[start, size] == @numbers
      self
    end

    def found
      [@snippet, @snippet.covering(@firsts)]
    end
  end
end
