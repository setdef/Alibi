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

  # Other tools read alibi files by this schema, so a copy of Alibi carries the one for the format it writes.
  def test_the_gem_carries_the_kdl_schema_of_the_alibi_file_format
    spec = Gem::Specification.load(File.join(ROOT, "alibi.gemspec"))

    assert_includes(spec.files, "schemas/alibi-file.kdl-schema.kdl")
  end

  # `alibi init --example` reads the examples at run time, from beside lib/, so a build that leaves them out can't run
  # it.
  def test_the_gem_carries_each_example_alibi_file_that_init_starts_from
    spec = Gem::Specification.load(File.join(ROOT, "alibi.gemspec"))
    examples = Dir.glob("examples/alibi/*.kdl", base: ROOT)

    assert_empty(examples - spec.files)
    refute_empty(examples)
  end
end
