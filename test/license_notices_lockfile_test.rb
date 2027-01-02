# frozen_string_literal: true

require_relative("test_helper")

# After test_helper, so that SimpleCov measures it.
require_relative("../tasks/license_notices")

class LicenseNoticesLockfileTest < Minitest::Test
  LOCKFILE = <<~LOCK
    GEM
      remote: https://rubygems.org/
      specs:
        ferro-kdl (0.9.1-arm64-darwin)
        ferro-kdl (0.9.1-x86_64-linux-gnu)
        ferro-std (0.1.6)
        rake (13.3.0)

    PLATFORMS
      ruby
  LOCK
  private_constant(:LOCKFILE)

  def test_the_gems_are_the_ferro_gems_that_a_lockfile_locks
    gems = [["ferro-kdl", "0.9.1"], ["ferro-std", "0.1.6"]].to_h

    assert_equal(gems, LicenseNotices.locked(LOCKFILE))
  end

  def test_a_lockfile_with_no_ferro_gem_is_refused
    error = assert_raises(ArgumentError) { LicenseNotices.locked("GEM\n  specs:\n    rake (13.3.0)\n") }

    assert_equal("the lockfile has no Ferro gem", error.message)
  end
end
