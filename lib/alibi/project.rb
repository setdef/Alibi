# frozen_string_literal: true

module Alibi
  class Project
    def initialize(root, listing)
      @root = root
      @listing = listing
      freeze
    end

    def paths
      @listing.paths.select { |path| regular?(path) }
    end

    def file(path)
      ProjectFile.new(path, File.binread(File.join(@root, path)))
    end

    private def regular?(path)
      # A listing may name a tracked file that was deleted, and a symlink,
      # which Alibi never follows out of the project.
      File.lstat(File.join(@root, path)).file?
    rescue Errno::ENOENT
      false
    end
  end
end
