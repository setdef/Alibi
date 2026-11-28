# frozen_string_literal: true

require "test_helper"
require "tmpdir"

# What Alibi says on a computer with no git on its PATH, where it can't tell whether a working tree holds a folder.
class MissingGitTest < Minitest::Test
  MESSAGE = "git isn't on the PATH, and Alibi needs it to tell whether a folder is in a git working tree: " \
    "install git, or add the folder that holds it to the PATH"
  private_constant(:MESSAGE)

  def test_looking_for_a_working_tree_is_an_error_that_says_how_to_get_git
    # A folder with nothing in it, so that no system has a `git` in it.
    Dir.mktmpdir("alibi-missing-git-") do |folder|
      error = assert_raises(Alibi::Error) do
        Alibi::GitListing.toplevel(folder, environment: { PATH: folder }.transform_keys(&:to_s))
      end

      assert_equal(MESSAGE, error.message)
    end
  end
end
