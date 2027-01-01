# frozen_string_literal: true

module Alibi
  class Verdicts
    include Enumerable

    def initialize(files, project:)
      @files = files
      @project = project
      freeze
    end

    def each
      # A file that can't be read has had its error line written, and has no verdict.
      @files.map(nil) do |name, path, file|
        path.refuse_outside
        yield([name, file.check(@project, name:), Advice.new(name)])
      end
      self
    end
  end
end
