# frozen_string_literal: true

require "test_helper"

class GemspecTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  private_constant(:ROOT)

  # Alibi reads its command line, and writes its --help, from this file at run time, so a build of Alibi that leaves it
  # out can't run.
  def test_the_gem_carries_the_usage_spec_that_alibi_reads_at_run_time
    spec = Gem::Specification.load(File.join(ROOT, "alibi.gemspec"))

    assert_includes(spec.files, "alibi.usage.kdl")
  end
end
