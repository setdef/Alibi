# frozen_string_literal: true

require "find"

module Alibi
  class FolderListing
    def initialize(root)
      @root = root
      freeze
    end

    def paths
      prefix = File.join(@root, "")
      # Find never follows a symlink to a folder. It ignores a folder it can't
      # read unless told not to, and a check that skipped it would pass on files
      # it never saw. It lists the root too, which is no file of the project.
      Find.find(@root, ignore_error: false).filter_map { |path| path.delete_prefix(prefix) unless path == @root }
    end
  end
end
