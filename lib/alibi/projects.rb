# frozen_string_literal: true

module Alibi
  class Projects
    def containing(folder)
      root = GitListing.toplevel(folder)
      unless root
        raise(Error, "#{folder} isn't inside a git working tree: keep the alibi file in the project it checks")
      end

      Project.new(root, GitListing.new(root))
    end
  end
end
