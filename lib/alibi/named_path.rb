# frozen_string_literal: true

module Alibi
  class NamedPath
    def initialize(name, folder:)
      # Not `File.expand_path`, which reads `~x` as the home folder of a user, and fails when no user has that name.
      @path = File.absolute_path(name, folder)
      @folder = folder
      freeze
    end

    def refuse_outside
      return if inside?

      raise(
        Error,
        "is outside the folder where Alibi runs, which is where every glob starts: keep the alibi file in the " \
          "project, or, if this folder is below the top of the project, run Alibi at the top"
      )
    end

    def to_s
      @path
    end

    private def inside?
      # Two spellings of a path can lead to one folder, through a symlink or in another letter case, and Ruby gives the
      # folder where it runs in only one of them. So the folders are compared and not their names.
      Pathname.new(@path).ascend.drop(1).any? { |above| File.identical?(above, @folder) }
    end
  end
end
