# frozen_string_literal: true

require "open3"

module Alibi
  class GitListing
    GIT = %w[git -c core.fsmonitor=false].freeze
    private_constant(:GIT)

    LIST = %w[ls-files -z --cached --others --exclude-standard].freeze
    private_constant(:LIST)

    ENGLISH = { LC_ALL: "C" }.transform_keys(&:to_s).freeze
    private_constant(:ENGLISH)

    MISSING = "git isn't on the PATH, and Alibi needs it to tell whether a folder is in a git working tree: " \
      "install git, or add the folder that holds it to the PATH"
    private_constant(:MISSING)

    def self.toplevel(folder, environment: ENGLISH)
      # Git words its errors in the user's language unless it runs in the C locale.
      root, errors, status = capture(environment, *GIT, "-C", folder, "rev-parse", "--show-toplevel")
      return root.chomp if status.success?
      # Any other failure, such as a folder that is gone or a checkout that
      # someone else owns, says nothing about whether a working tree is here.
      return if errors.include?("not a git repository")

      raise(Error, "git couldn't find the working tree of #{folder}: #{errors.chomp}")
    rescue Errno::ENOENT
      # Without git, nothing says whether a working tree holds the folder, and a walk
      # would read the build output that git leaves out.
      raise(Error, MISSING)
    end

    def self.capture(environment, *command)
      # Open3 reads each of git's streams in a thread of its own. When Ctrl-C interrupts the wait, Open3
      # closes the streams under those threads, and Ruby would write a report of each one's IOError.
      reporting = Thread.report_on_exception
      begin
        Thread.report_on_exception = false
        Open3.capture3(environment, *command)
      ensure
        Thread.report_on_exception = reporting
      end
    end

    def initialize(root)
      @root = root
      freeze
    end

    def paths
      # Untracked files count, so a new file is checked before anyone stages
      # it, and ignored ones don't, so build output is never read.
      listing, errors, status = self.class.capture({}, *GIT, "-C", @root, *LIST)
      # A listing that failed is no listing: a check that read no files would pass.
      raise(Error, "git couldn't list the files of #{@root}: #{errors.chomp}") unless status.success?

      listing.split("\0").uniq
    end
  end
end
