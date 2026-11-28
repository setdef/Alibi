# frozen_string_literal: true

require "open3"

# Tells whether the command-line reference still matches the command-line spec.
#
# +docs/reference/cli.md+ is generated from +alibi.usage.kdl+. A hand edit to it, or a change to the spec that no one
# generated it again from, leaves it wrong. usage 7.4.1 has no check mode, so this class generates the reference again
# and compares it with the file, byte for byte.
#
# === Examples
#
#   UsageReferences.new(".").stale? # => false
class UsageReferences
  SPEC = "alibi.usage.kdl"
  REFERENCE = "docs/reference/cli.md"
  private_constant(:SPEC, :REFERENCE)

  # The command that generates the reference again, as CONTRIBUTING-style docs write it.
  def self.regenerate_command
    "usage generate markdown --file #{SPEC} --out-file #{REFERENCE}"
  end

  # A check of the reference and the spec in +folder+, the root of the project.
  def initialize(folder)
    @folder = folder
  end

  # Whether the reference is missing, or differs from what the spec generates now.
  def stale?
    path = File.join(@folder, REFERENCE)
    !File.file?(path) || File.read(path) != generated
  end

  # What `usage generate markdown` prints for the spec. The command writes a file, or standard output for `-`.
  private def generated
    spec = File.join(@folder, SPEC)
    output, error, status = Open3.capture3("usage", "generate", "markdown", "--file", spec, "--out-file", "-")
    raise(IOError, "usage generate markdown failed: #{error}") unless status.success?

    output
  end
end
