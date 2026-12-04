# frozen_string_literal: true

module Alibi
  class Lines
    def initialize(text)
      @text = text
      position = 0
      starts = text.each_line.map { |line| position.tap { position += line.bytesize } }
      # A text that ends with a line break, or has no text, has an empty line after it.
      starts << position if text.empty? || text.end_with?("\n")
      # The starts are sorted, so a search finds a match's line in log time.
      @starts = starts
      freeze
    end

    def number(offset)
      @starts.bsearch_index { |start| start > offset } || @starts.size
    end

    def column(offset)
      @text.byteslice(line_start(offset)...offset).to_s.length + 1
    end

    def at(offset)
      start = line_start(offset)
      @text.byteslice(start, (@text.byteindex("\n", offset) || @text.bytesize) - start).to_s
    end

    private def line_start(offset)
      @starts.slice(number(offset) - 1) #: Integer
    end
  end
end
