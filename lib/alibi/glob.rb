# frozen_string_literal: true

module Alibi
  class Glob
    def initialize(text)
      @text = text
      braces = Braces.new(text)
      @alternatives = braces.expansions.map { |pattern| Alternative.new(pattern) }
      freeze
      reason = ProjectPath.new(text).refusal || (crowding if braces.crowded?(@alternatives.size))
      raise(Error, "the glob #{text.inspect} #{reason}") if reason
    end

    def select(paths)
      paths.select { |path| matched?(path) }
    end

    def enters?(folder)
      @alternatives.any? { |alternative| alternative.enters?(folder) }
    end

    def to_s
      @text
    end

    private def crowding
      "has more than #{Braces::OPENINGS} `{`, or braces that stand for more than #{Braces::LIMIT} patterns: " \
        "give it fewer braces and choices"
    end

    private def matched?(path)
      @alternatives.any? { |alternative| alternative.match?(path) }
    end
  end
end
