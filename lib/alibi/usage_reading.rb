# frozen_string_literal: true

module Alibi
  class UsageReading
    def initialize(output)
      # The first token is the program's name. usage also accepts a command after a flag, but Alibi only as the first
      # word, so any later one stays among the words for BareWords to refuse.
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
      UsageFaults.new(@output.errors).refuse
      ParsedCommandLine.new(command: @command, flags:, files_before_separator: before, files_after_separator: after)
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
