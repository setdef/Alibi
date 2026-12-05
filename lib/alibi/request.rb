# frozen_string_literal: true

module Alibi
  class Request
    def initialize(parsed)
      @parsed = parsed
      BareWords.new(parsed.unseparated_files).refuse
      one_file_for_ids
      commands.each(&:refuse_incomplete)
    end

    def answers(usage_spec)
      [(VERSION if @parsed.flag?("version")), (@parsed.help(usage_spec) if @parsed.flag?("help"))].compact
    end

    def list?
      @parsed.list?
    end

    def init
      InitRequest.new(@parsed)
    end

    def add
      AddRequest.new(@parsed)
    end

    def remove
      RemoveRequest.new(@parsed)
    end

    def amend
      AmendRequest.new(@parsed)
    end

    def writing(locating, asking, out)
      commands.find(&:asked?)&.writing(locating:, asking:, out:)
    end

    def ids
      @parsed.values("id")
    end

    def alibi_files
      files = @parsed.alibi_files
      files.empty? ? yield : files
    end

    private def commands
      [init, add, remove, amend]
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
