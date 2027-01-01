# frozen_string_literal: true

require "find"

module Alibi
  class FoundFiles
    def initialize(root, glob)
      @root = root
      @glob = glob
      @reached = root
    end

    def paths
      # Find never follows a symlink to a folder. It ignores a folder it can't
      # read unless told not to, and a check that skipped it would pass on files
      # it never saw.
      Find.find(@root, ignore_error: false)
        .filter_map { |path| listed(path) }
        .sort!
    rescue SystemCallError => e
      # Find reads a folder right after it gives its path, so what it couldn't read is the last path it gave.
      raise(Unreadable.new(@reached, e, root: @root))
    end

    private def listed(path)
      @reached = path
      stat = File.lstat(path)
      relative = path.delete_prefix(File.join(@root, ""))
      Find.prune if stat.directory? && passed_by?(relative)
      relative if stat.file?
    end

    private def passed_by?(relative)
      @reached != @root && !@glob.enters?(relative)
    end
  end
end
