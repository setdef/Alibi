# frozen_string_literal: true

module Alibi
  class Question
    def initialize(name, text, instead: "fix the code instead", answer: "", subject: "")
      @name = name
      @text = text
      @instead = instead
      @start = TemplateStart.new(answer:, subject:)
      freeze
    end

    def to_s
      @name
    end

    def flag
      "--#{@name}-file"
    end

    def given(path)
      # Standard input is read once, so a `-` that gave an answer would give none when the command line runs again.
      "#{flag} #{(path == '-') ? 'PATH' : ShellWord.new(path)}"
    end

    def template
      @start.template(@text)
    rescue NoCommentCharacter => e
      raise(Error, "#{e.message}: give the answer to `#{@name}` in a file, with #{flag} PATH, or - for standard input")
    end

    def shown
      @text.lines(chomp: true).map { |line| "  #{line}".rstrip }
    end

    def stopped
      StoppedAtQuestion.new("nothing was written, since `#{@name}` has no answer: #{@instead}")
    end

    def how_to_stop
      "to stop instead, and write nothing: #{@instead}"
    end

    def missing(cause, *remedies)
      Unanswered.new(self, cause, remedies)
    end
  end
end
