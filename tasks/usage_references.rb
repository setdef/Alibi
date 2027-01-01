# frozen_string_literal: true

require "open3"

# Compares the command-line reference with the spec it is generated from, since usage has no check mode.
class UsageReferences
  SPEC = "alibi.usage.kdl"
  REFERENCE = "docs/reference/cli.md"
  private_constant(:SPEC, :REFERENCE)

  # The command to run when the reference is stale.
  def self.regenerate_command
    "usage generate markdown --file #{SPEC} --out-file #{REFERENCE}"
  end

  # +folder+ is the project root.
  def initialize(folder)
    @folder = folder
  end

  # True when the reference is missing, too.
  def stale?
    path = File.join(@folder, REFERENCE)
    !File.file?(path) || File.read(path) != generated
  end

  private def generated
    spec = File.join(@folder, SPEC)
    output, error, status = Open3.capture3("usage", "generate", "markdown", "--file", spec, "--out-file", "-")
    raise(IOError, "usage generate markdown failed: #{error}") unless status.success?

    output
  end
end
