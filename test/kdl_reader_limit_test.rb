# frozen_string_literal: true

require "test_helper"
require "timeout"

# The time limit around `KDL.parse`, which ends from outside a parse that the kdl gem never finishes.
class KdlReaderLimitTest < Minitest::Test
  def test_a_parse_that_takes_longer_than_the_limit_is_an_error_that_says_how_long
    # The outer limit turns a limit that doesn't work into a failing test, not a suite that hangs.
    error = Timeout.timeout(10) do
      assert_raises(Alibi::Error) { reader("/*", limit: 0.05).nodes }
    end

    assert_equal("reading the alibi file as KDL took longer than 0.05 seconds, so Alibi gave up", error.message)
  end

  def test_a_parse_inside_the_limit_gives_its_nodes
    assert_equal(["files"], reader(%(files "a"\n), limit: 5).nodes.map(&:name))
  end

  private def reader(text, **)
    Alibi::AlibiFile::KdlReader.new(text, **)
  end
end
