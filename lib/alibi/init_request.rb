# frozen_string_literal: true

# A class loads after the modules it includes, and `alibi.rb` loads files in the order of their names.
require_relative("names_alibi_file")
require_relative("takes_answers")

module Alibi
  class InitRequest
    include NamesAlibiFile
    include TakesAnswers

    FLAGS = {
      files: "write the glob of the files the alibi file applies to, as --files GLOB",
      pattern: "write the regular expression that finds what it bans, as --pattern REGEX",
    }.freeze
    private_constant(:FLAGS)

    def initialize(parsed)
      @parsed = parsed
      freeze
    end

    def asked?
      @parsed.init?
    end

    def writing(locating, asking, out)
      Initializing.new(self, locating:, asking:, out:)
    end

    def refuse_incomplete
      # `alibi init --help` asks for the help, which needs no alibi file.
      return unless @parsed.init? && !@parsed.flag?("help")

      # clig.dev asks for concise help when a command that needs arguments gets none, and a fault would hide it.
      raise(BareCommand, "init") if @parsed.bare?

      faults = [unnamed_file, *FLAGS.map { |flag, advice| missing(flag, advice) }].compact
      raise(UsageError.new(*faults)) unless faults.empty?
    end

    private def unnamed_file
      return unless @parsed.alibi_files.empty?

      "alibi init needs the alibi file to write: write alibi init FILE.kdl --files GLOB --pattern REGEX, " \
        "or alibi init FILE.kdl --example NAME"
    end

    private def missing(flag, advice)
      return if @parsed.flag?(flag.to_s) || @parsed.flag?("example")

      "--#{flag} is missing: #{advice}, or start from an example with --example NAME"
    end
  end
end
