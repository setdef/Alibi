# frozen_string_literal: true

module Alibi
  class Verdicts
    def initialize(files, projects:, out:)
      @files = files
      @projects = projects
      @out = out
      freeze
    end

    def write
      statuses = @files.map(ExitStatus::ERRORED) { |name, path, file| report_on(name, path, file) }
      # The highest status wins, so an error in any alibi file outweighs a failure.
      statuses.max
    end

    private def report_on(name, path, file)
      verdict = file.check(@projects.containing(File.dirname(path)))
      Report.new(name, verdict).write(@out)
      verdict.passed? ? ExitStatus::PASSED : ExitStatus::FAILED
    end
  end
end
