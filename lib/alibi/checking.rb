# frozen_string_literal: true

module Alibi
  class Checking
    def initialize(files, projects:, out:)
      @files = files
      @projects = projects
      @out = out
      freeze
    end

    def run
      passes = Verdicts.new(@files, projects: @projects).map do |name, verdict, advice|
        Report.new(name, verdict, advice).write(@out)
        verdict.passed?
      end
      ExitStatus.of(passes, named: @files.size)
    end
  end
end
