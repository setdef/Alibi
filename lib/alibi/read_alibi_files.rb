# frozen_string_literal: true

module Alibi
  class ReadAlibiFiles
    include Enumerable

    def initialize(files, named:)
      @files = files
      @named = named
      freeze
    end

    def each(&)
      @files.each(&)
    end

    def complete?
      @files.size == @named
    end
  end
end
