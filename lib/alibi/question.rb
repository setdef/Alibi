# frozen_string_literal: true

module Alibi
  class Question
    def initialize(name, text, instead: "fix the code instead")
      @name = name
      @text = text
      @instead = instead
      freeze
    end

    def to_s
      @name
    end

    def flag
      "--#{@name}-file"
    end

    def template
      Template.new(@text)
    end

    def shown
      @text.lines(chomp: true).map { |line| "  #{line}".rstrip }
    end

    def stopped
      Stopped.new("nothing was written, since `#{@name}` has no answer: #{@instead}")
    end

    def how_to_stop
      "to stop instead, and write nothing: #{@instead}"
    end

    def missing(cause, *remedies)
      Unanswered.new(self, cause, remedies)
    end
  end
end
