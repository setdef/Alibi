# frozen_string_literal: true

module Alibi
  class Match
    def initialize(path:, line:, text:, last_line: line, column: 1)
      @path = path
      @lines = line..last_line
      @text = text
      @column = column
      freeze
    end

    def starts_before?(line)
      @lines.begin < line
    end

    def within?(lines)
      lines.cover?(@lines)
    end

    def starts_on?(line)
      on == line
    end

    def span
      @lines
    end

    def address
      "#{on}:#{@column}"
    end

    def to_s
      "#{on}: #{@text}"
    end

    def alibi(snippet, answers, occurrence)
      AlibiFile::Alibi.new(path: @path, snippet:, answers:, occurrence:)
    end

    def failure(alibis)
      count = alibis.size
      return self if count.zero?

      # One alibi for each match, so each reason is tied to one place.
      "#{on}: #{count} alibis excuse this match: #{Series.new(alibis)}; keep one: #{@text}" if count > 1
    end

    private def on
      "#{@path}:#{@lines.begin}"
    end
  end
end
