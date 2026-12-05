# frozen_string_literal: true

module Alibi
  class Verdicts
    include Enumerable

    def initialize(files, projects:)
      @files = files
      @projects = projects
      freeze
    end

    def each
      # A file that can't be read has had its error line written, and has no verdict.
      @files.map(nil) do |name, path, file|
        yield([name, file.check(@projects.containing(File.dirname(path)), name:), Advice.new(file, name)])
      end
      self
    end
  end
end
