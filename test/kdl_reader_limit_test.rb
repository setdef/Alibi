# frozen_string_literal: true

require "test_helper"
require "timeout"

# The time limit on reading an alibi file as KDL, which stops a fault of the kdl gem that nobody has found yet. The
# parsers here stand in for the gem, since no fault is known that the workarounds don't already stop.
class KdlReaderLimitTest < Minitest::Test
  # A parser that never finishes, as the gem's tokenizer did in a block comment with no end.
  class Hung
    def parse(_text)
      sleep
    end
  end
  private_constant(:Hung)

  # A parser that reads as the gem does.
  class Quick
    def parse(text)
      KDL::Parser.new.parse(text)
    end
  end
  private_constant(:Quick)

  def test_a_parse_that_takes_longer_than_the_limit_is_an_error_that_says_how_long
    # The outer limit turns a limit that doesn't work into a failing test, not a suite that hangs.
    error = Timeout.timeout(10) do
      assert_raises(Alibi::Error) { reader(limit: 0.05, parser: Hung.new).nodes }
    end

    assert_equal("reading the alibi file as KDL took longer than 0.05 seconds, so Alibi gave up", error.message)
  end

  def test_a_parse_inside_the_limit_gives_its_nodes
    assert_equal(["files"], reader(limit: 5, parser: Quick.new).nodes.map(&:name))
  end

  private def reader(**)
    Alibi::AlibiFile::KdlReader.new(%(files "a"\n), **)
  end
end
