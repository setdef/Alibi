# frozen_string_literal: true

require "optparse"

module Alibi
  class Request
    USAGE = "Usage: alibi [FILE.kdl ...] [--version] [--help]\n       alibi list [FILE.kdl ...]"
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

    COMMAND = "list"
    ALONE = "--version and --help take no command or alibi file"
    private_constant(:COMMAND, :ALONE)

    def initialize(arguments)
      @options = {} #: Hash[Symbol, bool]
      @alibi_files = [] #: Array[String]
      @list = arguments.first == COMMAND
      # The block gets each argument before a `--`; order returns the ones after it.
      after = PARSER.order(@list ? arguments.drop(1) : arguments, into: @options) do |argument|
        @alibi_files << file_named(argument)
      end
      @alibi_files.concat(after)
    rescue OptionParser::ParseError => e
      raise(UsageError, e.message)
    end

    def answers
      raise(UsageError, ALONE) if @options.any? && (@list || @alibi_files.any?)

      [(VERSION if @options[:version]), (USAGE if @options[:help])].compact
    end

    def list?
      @list
    end

    def alibi_files
      @alibi_files.empty? ? yield : @alibi_files
    end

    private def file_named(argument)
      # No command's name will have a `.` or a `/`, so a command added later can't change
      # what an existing command line does.
      return argument if argument.match?(%r{[./]})

      raise(UsageError, only_first(argument)) if argument == COMMAND

      raise(UsageError, "#{argument} isn't an Alibi command: to check a file of that name, write ./#{argument}")
    end

    private def only_first(command)
      "#{command} is a command only as the first argument: to check a file of that name, write ./#{command}"
    end
  end
end
