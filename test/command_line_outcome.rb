# frozen_string_literal: true

require "json"
require "open3"

# What a command line comes to, as `usage explain` and Alibi's Request each say it: refused, or accepted with the flags
# it names and the alibi files it gives.
module CommandLineOutcome
  Outcome = Data.define(:refused, :flags, :files)
  REFUSED = Outcome.new(refused: true, flags: [], files: [])
  public_constant(:Outcome, :REFUSED)

  # Asks `usage explain` how a command line binds to the spec.
  class Usage
    SPEC = File.expand_path("../alibi.usage.kdl", __dir__)
    BAD_ROLES = %w[unread refused].freeze
    private_constant(:SPEC, :BAD_ROLES)

    # The outcome of +argv+, the words after `alibi`.
    def outcome(argv)
      out, status = Open3.capture2("usage", "explain", "--format", "json", "-f", SPEC, "--", "alibi", *argv)
      raise(IOError, "usage explain failed on #{argv.inspect}") unless status.success?

      read(JSON.parse(out))
    end

    private def read(report)
      roles = report["tokens"].flat_map { |token| token["roles"] }
      return REFUSED if refused?(report, roles)

      flags = roles.filter_map { |role| role["name"] if role["kind"] == "flag" }
      files = roles.flat_map { |role| (role["kind"] == "arg") ? role["values"] : [] }
      Outcome.new(refused: false, flags: flags.sort, files:)
    end

    private def refused?(report, roles)
      report["refused"] || !report["errors"].empty? || roles.any? { |role| BAD_ROLES.include?(role["kind"]) }
    end
  end

  # Asks Alibi's Request.
  class Parsed
    # The outcome of +argv+, the words after `alibi`.
    def outcome(argv)
      request = Alibi::Request.new(Alibi::OptionReading.new(argv).read)
      answers = request.answers
      Outcome.new(refused: false, flags: flags(answers), files: request.alibi_files { [] })
    rescue Alibi::UsageError
      REFUSED
    end

    # --version answers with the version, and --help with a line that says how to use Alibi.
    private def flags(answers)
      version = ("version" if answers.include?(Alibi::VERSION))
      help = ("help" if answers.any? { |line| line != Alibi::VERSION })
      [help, version].compact
    end
  end
end
