# frozen_string_literal: true

require "optparse"

module Alibi
  class Request
    USAGE = "Usage: alibi [FILE.kdl ...] [--version] [--help]"
    private_constant(:USAGE)

    PARSER = OptionParser.new do |options|
      # Parsing doesn't change an OptionParser, so every request shares this one.
      # An abbreviation such as --vers would shadow the options a later version adds.
      options.require_exact = true
      options.on("--version")
      options.on("--help")
    end
    PARSER.freeze
    private_constant(:PARSER)

    def initialize(arguments)
      @options = {} #: Hash[Symbol, bool]
      @alibi_files = [] #: Array[String]
      # The block gets each argument before a `--`; order returns the ones after it.
      after = PARSER.order(arguments, into: @options) { |argument| @alibi_files << file_named(argument) }
      @alibi_files.concat(after)
    rescue OptionParser::ParseError => e
      raise(UsageError, e.message)
    end

    def answers
      raise(UsageError, "--version and --help take no alibi file") unless @alibi_files.empty? || @options.empty?

      [(VERSION if @options[:version]), (USAGE if @options[:help])].compact
    end

    def alibi_files
      @alibi_files.empty? ? yield : @alibi_files
    end

    private def file_named(argument)
      # No command's name will have a `.` or a `/`, so a command added later can't change
      # what an existing command line does.
      return argument if argument.match?(%r{[./]})

      raise(UsageError, "#{argument} isn't an Alibi command: to check a file of that name, write ./#{argument}")
    end
  end
end
