# frozen_string_literal: true

module Alibi
  class Glob
    def initialize(text)
      @text = text
      @alternatives = Braces.new(text).expansions.map { |expansion| Alternative.new(expansion) }
      freeze
      reason = ProjectPath.new(text).refusal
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

    private def matched?(path)
      @alternatives.any? { |alternative| alternative.match?(path) }
    end
  end
end
