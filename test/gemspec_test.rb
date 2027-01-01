# frozen_string_literal: true

require "test_helper"

class GemspecTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  private_constant(:ROOT)

  def test_the_gem_carries_the_usage_spec_that_alibi_reads_at_run_time
    spec = Gem::Specification.load(File.join(ROOT, "alibi.gemspec"))

    assert_includes(spec.files, "alibi.usage.kdl")
  end

  def test_the_gem_carries_the_kdl_schema_of_the_alibi_file_format
    spec = Gem::Specification.load(File.join(ROOT, "alibi.gemspec"))

    assert_includes(spec.files, "schemas/alibi-file.kdl-schema.kdl")
  end

  def test_the_gem_carries_each_example_alibi_file_that_init_starts_from
    spec = Gem::Specification.load(File.join(ROOT, "alibi.gemspec"))
    examples = Dir.glob("examples/alibi/*.kdl", base: ROOT)

    assert_empty(examples - spec.files)
    refute_empty(examples)
  end
end
