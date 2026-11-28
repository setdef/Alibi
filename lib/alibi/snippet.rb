# frozen_string_literal: true

module Alibi
  class Snippet
    def initialize(text)
      @lines = text.each_line(chomp: true).map(&:lstrip).freeze
      raise(Error, "an empty snippet: copy into it the lines that hold the alibi's match") if @lines.empty?

      freeze
    end

    def places_in(index)
      index.places(self)
    end

    def covering(firsts)
      firsts.map { |first| first..(first + @lines.size - 1) }
    end

    def search(numbers)
      found = @lines.filter_map { |line| numbers[line] }
      Search.new(self, found) if found.size == @lines.size
    end

    def eql?(other)
      other.is_a?(Snippet) && other.same_lines?(@lines)
    end

    def ==(other)
      eql?(other)
    end

    def same_lines?(lines)
      @lines == lines
    end

    def hash
      @lines.hash
    end

    def to_s
      %("#{@lines.first}")
    end
  end
end
