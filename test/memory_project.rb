# frozen_string_literal: true

module Alibi
  class MemoryProject
    attr_reader(:checks)

    def initialize(*files)
      @files = files.to_h
      @checks = 0
    end

    def paths(_glob)
      @checks += 1
      @files.keys
    end

    def file(path)
      ProjectFile.new(path, @files[path])
    end
  end
end
