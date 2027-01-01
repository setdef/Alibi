# frozen_string_literal: true

module Alibi
  class AlibiFolder
    PATH = ".config/alibi"
    NONE = "no alibi files in #{PATH}/: name one on the command line, run Alibi at the top of the project if this " \
      "folder isn't it, or write one with alibi init".freeze
    private_constant(:PATH, :NONE)

    def initialize(folder)
      @folder = folder
      freeze
    end

    def names
      names = Dir.glob("*.kdl", base: File.join(@folder, PATH))
      raise(Error, NONE) if names.empty?

      names.map { |name| "#{PATH}/#{name}" }
    end
  end
end
