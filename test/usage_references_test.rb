# frozen_string_literal: true

require "fileutils"
require "tmpdir"
require_relative("test_helper")

# SimpleCov starts in test_helper, so it must load before the code it measures.
require_relative("../tasks/usage_references")

# Checks that the gate finds a command-line reference that is missing, edited by hand, or older than the spec.
class UsageReferencesTest < Minitest::Test
  SPEC = File.expand_path("../alibi.usage.kdl", __dir__)
  private_constant(:SPEC)

  def test_the_command_that_generates_the_reference_again_names_the_spec_and_the_reference
    assert_equal(
      "usage generate markdown --file alibi.usage.kdl --out-file docs/reference/cli.md",
      UsageReferences.regenerate_command
    )
  end

  def test_a_reference_that_the_spec_generated_is_not_stale
    in_project { |folder| refute_predicate(UsageReferences.new(folder), :stale?) }
  end

  def test_the_command_that_generates_the_reference_again_makes_a_reference_that_is_not_stale
    in_project do |folder|
      FileUtils.rm_f(File.join(folder, "docs/reference/cli.md"))
      system(*UsageReferences.regenerate_command.split, chdir: folder, exception: true, out: File::NULL, err: File::NULL)

      refute_predicate(UsageReferences.new(folder), :stale?)
    end
  end

  def test_a_reference_edited_by_hand_is_stale
    in_project do |folder|
      File.write(File.join(folder, "docs/reference/cli.md"), " ", mode: "a")

      assert_predicate(UsageReferences.new(folder), :stale?)
    end
  end

  def test_a_reference_older_than_the_spec_is_stale
    in_project do |folder|
      File.write(File.join(folder, "alibi.usage.kdl"), %(\nflag "--quiet" help="Print less"\n), mode: "a")

      assert_predicate(UsageReferences.new(folder), :stale?)
    end
  end

  def test_a_missing_reference_is_stale
    in_project do |folder|
      FileUtils.rm_f(File.join(folder, "docs/reference/cli.md"))

      assert_predicate(UsageReferences.new(folder), :stale?)
    end
  end

  def test_a_spec_that_usage_refuses_is_an_error
    in_project do |folder|
      File.write(File.join(folder, "alibi.usage.kdl"), "flag {")

      assert_raises(IOError) { UsageReferences.new(folder).stale? }
    end
  end

  # A project folder with the spec and the reference that usage generates from it.
  private def in_project
    Dir.mktmpdir do |folder|
      FileUtils.mkdir_p(File.join(folder, "docs/reference"))
      FileUtils.cp(SPEC, folder)
      system(*UsageReferences.regenerate_command.split, chdir: folder, exception: true, out: File::NULL, err: File::NULL)
      yield(folder)
    end
  end
end
