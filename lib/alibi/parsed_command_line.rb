# frozen_string_literal: true

module Alibi
  class ParsedCommandLine
    COMMANDS = %w[add amend init list remove].freeze
    public_constant(:COMMANDS)

    def initialize(command: nil, flags: {}, files_before_separator: [], files_after_separator: [])
      @command = command
      @flags = flags
      @files_before_separator = files_before_separator
      @files_after_separator = files_after_separator
      freeze
    end

    def list?
      @command == "list"
    end

    def init?
      @command == "init"
    end

    def add?
      @command == "add"
    end

    def amend?
      @command == "amend"
    end

    def remove?
      @command == "remove"
    end

    def bare?
      @flags.empty? && alibi_files.empty?
    end

    def help(usage_spec)
      usage_spec.help(@command)
    end

    def flag?(name)
      @flags.key?(name.to_sym)
    end

    def values(name)
      @flags.fetch(name.to_sym, []).dup
    end

    def alibi_files
      @files_before_separator + @files_after_separator
    end

    def unseparated_files
      @files_before_separator.dup
    end
  end
end
