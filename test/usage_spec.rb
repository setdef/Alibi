# frozen_string_literal: true

require "json"
require "open3"
require "shellwords"

# The command line that alibi.usage.kdl describes, as `usage generate json` prints it.
class UsageSpec
  PATH = File.expand_path("../alibi.usage.kdl", __dir__)
  private_constant(:PATH)

  def self.load
    output, status = Open3.capture2("usage", "generate", "json", "--file", PATH)
    raise(IOError, "usage generate json failed") unless status.success?

    new(JSON.parse(output))
  end

  def initialize(json)
    @json = json
  end

  # Every way to type each flag, such as "--version".
  def switches
    @json.dig("cmd", "flags").flat_map do |flag|
      flag["short"].map { |name| "-#{name}" } + flag["long"].map { |name| "--#{name}" }
    end
  end

  # The name of each positional argument.
  def arguments
    @json.dig("cmd", "args").map { |argument| argument["name"] }
  end

  # The words after `alibi` in each example the spec gives.
  def examples
    @json["examples"].map { |example| Shellwords.split(example["code"]).drop(1) }
  end
end
