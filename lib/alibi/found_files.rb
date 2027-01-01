# frozen_string_literal: true

require "find"

module Alibi
  class FoundFiles
    def initialize(root, glob)
      @root = root
      @glob = glob
      freeze
    end

    def paths
      # Otherwise Find skips a folder it can't read, and a check would pass on files it never saw.
      Find.find(@root, ignore_error: false)
        .filter_map { |path| listed(path) }
        .sort!
    end

    private def listed(path)
      stat = File.lstat(path)
      relative = path.delete_prefix(File.join(@root, ""))
      Find.prune if stat.directory? && path != @root && !@glob.enters?(relative)
      relative if stat.file?
    end
  end
end
