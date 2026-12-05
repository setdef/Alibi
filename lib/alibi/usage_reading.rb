# frozen_string_literal: true

module Alibi
  class UsageReading
    def initialize(output)
      # The first word is the program's name. usage reads a command after the flags, but Alibi only as the first word,
      # so a command after a flag is one of the words that name alibi files, for a request to refuse.
      tokens = output.tokens.drop(1)
      words = tokens.map { |token| UsageWord.new(token) }
      commands = words.first(1).select(&:command?)
      @command = commands.first&.to_s
      @output = output
      @words = words.drop(commands.size)
      freeze
    end

    def read
      flags = UsageValues.new(@output).to_h
      parsed = ParsedCommandLine.new(
        command: @command, flags:, files_before_separator: before, files_after_separator: after
      )
      UsageFaults.new(@output.errors).refuse(parsed)
      parsed
    end

    private def before
      @words.first(separator_at).flat_map(&:file_names)
    end

    private def after
      @words.drop(separator_at + 1).flat_map(&:file_names)
    end

    private def separator_at
      @words.index(&:separator?) || @words.size
    end
  end
end
