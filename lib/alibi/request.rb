# frozen_string_literal: true

module Alibi
  class Request
    def initialize(parsed)
      @parsed = parsed
      parsed.unseparated_files.each { |argument| file_named(argument) }
      one_file_for_ids
      init.refuse_incomplete
      add.refuse_incomplete
    end

    def answers(usage_spec)
      [(VERSION if @parsed.flag?("version")), (@parsed.help(usage_spec) if @parsed.flag?("help"))].compact
    end

    def list?
      @parsed.list?
    end

    def init?
      @parsed.init?
    end

    def init
      InitRequest.new(@parsed)
    end

    def add?
      @parsed.add?
    end

    def add
      AddRequest.new(@parsed)
    end

    def writing(locating, asking, out)
      return Initializing.new(init, locating:, asking:, out:) if init?

      Adding.new(add, locating:, asking:, out:) if add?
    end

    def ids
      @parsed.values("id")
    end

    def alibi_files
      files = @parsed.alibi_files
      files.empty? ? yield : files
    end

    private def file_named(argument)
      # No command's name will have a `.` or a `/`, so a command added later can't change
      # what an existing command line does.
      return if argument.match?(%r{[./]})

      raise(UsageError, only_first(argument)) if ParsedCommandLine::COMMANDS.include?(argument)

      raise(UsageError, "#{argument} isn't an Alibi command: to check a file of that name, write ./#{argument}")
    end

    private def only_first(command)
      "#{command} is a command only as the first argument: to check a file of that name, write ./#{command}"
    end

    private def one_file_for_ids
      files = @parsed.alibi_files
      # Help added to the end of any command line is help, so it is no time to refuse the rest of it.
      return if files.one? || ids.empty? || @parsed.flag?("help")

      named = Count.new(files.size, "alibi file", "alibi files")
      why = "--id lists from exactly one alibi file, and this command line names #{named}"
      raise(UsageError, "#{why}: write alibi list FILE.kdl --id ID")
    end
  end
end
