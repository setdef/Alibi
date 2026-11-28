# frozen_string_literal: true

module Alibi
  class Projects
    def initialize(folder)
      @folder = folder
      freeze
    end

    def containing(folder)
      root = GitListing.toplevel(folder)
      return Project.new(root, GitListing.new(root)) if root

      Project.new(@folder, FolderListing.new(@folder))
    end
  end
end
