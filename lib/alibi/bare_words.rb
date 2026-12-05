# frozen_string_literal: true

module Alibi
  class BareWords
    def initialize(words)
      @words = words
      freeze
    end

    def refuse
      @words.each { |word| refuse_word(word) }
    end

    private def refuse_word(word)
      # No command's name will have a `.` or a `/`, so a command added later can't change
      # what an existing command line does.
      return if word.match?(%r{[./]})

      raise(UsageError, only_first(word)) if ParsedCommandLine::COMMANDS.include?(word)

      raise(UsageError, "#{word} isn't an Alibi command: to check a file of that name, write ./#{word}")
    end

    private def only_first(command)
      "#{command} is a command only as the first argument: to check a file of that name, write ./#{command}"
    end
  end
end
