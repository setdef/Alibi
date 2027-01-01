# frozen_string_literal: true

require "find"

module Alibi
  class Project
    def initialize(root)
      @root = root
      freeze
    end

    def paths(glob)
      prefix = File.join(@root, "")
      # Find never follows a symlink to a folder. It ignores a folder it can't
      # read unless told not to, and a check that skipped it would pass on files
      # it never saw.
      found = Find.find(@root, ignore_error: false).filter_map { |path| listed(path, path.delete_prefix(prefix), glob) }
      found.sort!
    end

    def file(path)
      ProjectFile.new(path, File.binread(File.join(@root, path)))
    end

    private def listed(path, relative, glob)
      Find.prune if passed_by?(path, relative, glob)
      relative if File.lstat(path).file?
    end

    private def passed_by?(path, relative, glob)
      path != @root && File.lstat(path).directory? && !glob.enters?(relative)
    end
  end
end
