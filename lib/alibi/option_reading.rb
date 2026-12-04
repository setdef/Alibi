# frozen_string_literal: true

require "optparse"

module Alibi
  class OptionReading
    PARSER = OptionParser.new do |options|
      # Parsing doesn't change an OptionParser, so every reading shares this one.
      # An abbreviation such as --vers would shadow the options a later version adds.
      options.require_exact = true
      options.on("--version")
      options.on("--help")
    end
    PARSER.freeze
    private_constant(:PARSER)

    def initialize(arguments)
      @arguments = arguments
      freeze
    end

    def read
      flags, before, after = order
      command = (ParsedCommandLine::COMMAND if list?)
      ParsedCommandLine.new(command:, flags:, files_before_separator: before, files_after_separator: after)
    rescue OptionParser::ParseError => e
      raise(UsageError, e.message)
    end

    private def order
      flags = {} #: Hash[Symbol, bool]
      before = [] #: Array[String]
      # The block gets each argument before a `--`; order returns the ones after it.
      after = PARSER.order(words, into: flags) { |argument| before << argument }
      [flags.keys.map(&:to_s), before, after]
    end

    private def list?
      @arguments.first == ParsedCommandLine::COMMAND
    end

    private def words
      list? ? @arguments.drop(1) : @arguments
    end
  end
end
