# frozen_string_literal: true

module Alibi
  class Glob
    def initialize(text)
      @text = text
      freeze
      # Other faults wait for #alternatives, so that someone can list the alibis of a file whose glob has one.
      reason = ProjectPath.new(text).refusal
      raise(Error, "the glob #{text.inspect} #{reason}") if reason
    end

    def alternatives
      Alternatives.new(@text)
    end

    def files_in(project)
      opened = alternatives
      paths = opened.select(project.paths(opened))
      paths.empty? ? raise(unmatched) : paths
    end

    def to_s
      @text
    end

    private def unmatched
      Error.new(
        "the glob #{@text.inspect} matches no file in the project: check it for a typo, or delete the alibi file"
      )
    end
  end
end
