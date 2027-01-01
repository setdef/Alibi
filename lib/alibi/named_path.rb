# frozen_string_literal: true

module Alibi
  class NamedPath
    def initialize(name, folder:)
      # Not `File.expand_path`, which reads `~x` as a user's home folder.
      @path = File.absolute_path(name, folder)
      @folder = folder
      freeze
    end

    def refuse_outside
      return if inside?

      raise(
        Error,
        "is outside the folder where Alibi runs, which is where every glob starts: keep the alibi file in the " \
          "project, or run Alibi at the top of the project if this folder isn't it"
      )
    end

    def to_s
      @path
    end

    private def inside?
      # A symlink or another letter case can give one folder two names.
      Pathname.new(@path).ascend.drop(1).any? { |above| File.identical?(above, @folder) }
    end
  end
end
