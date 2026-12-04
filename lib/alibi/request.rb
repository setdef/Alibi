# frozen_string_literal: true

module Alibi
  class Request
    USAGE = "Usage: alibi [FILE.kdl ...] [--version] [--help]\n       alibi list [FILE.kdl ...]"
    private_constant(:USAGE)

    ALONE = "--version and --help take no command or alibi file"
    private_constant(:ALONE)

    def initialize(parsed)
      @parsed = parsed
      parsed.unseparated_files.each { |argument| file_named(argument) }
    end

    def answers
      raise(UsageError, ALONE) if flags? && (list? || @parsed.alibi_files.any?)

      [(VERSION if @parsed.flag?("version")), (USAGE if @parsed.flag?("help"))].compact
    end

    def list?
      @parsed.list?
    end

    def alibi_files
      files = @parsed.alibi_files
      files.empty? ? yield : files
    end

    private def flags?
      @parsed.flag?("version") || @parsed.flag?("help")
    end

    private def file_named(argument)
      # No command's name will have a `.` or a `/`, so a command added later can't change
      # what an existing command line does.
      return if argument.match?(%r{[./]})

      raise(UsageError, only_first(argument)) if argument == ParsedCommandLine::COMMAND

      raise(UsageError, "#{argument} isn't an Alibi command: to check a file of that name, write ./#{argument}")
    end

    private def only_first(command)
      "#{command} is a command only as the first argument: to check a file of that name, write ./#{command}"
    end
  end
end
