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
      # A written glob isn't a typo, since `alibi init` refuses one that matches no file.
      Fault.new(
        "the glob #{@text.inspect} matches no file under the folder where Alibi runs",
        remedy: "run Alibi at the top of the project if this folder isn't it, or check the glob for a typo",
        written: "run Alibi at the top of the project if this folder isn't it, delete the alibi file if the project " \
          "no longer has such files, or, if they moved, write a new alibi file for them with alibi init"
      )
    end
  end
end
