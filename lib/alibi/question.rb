# frozen_string_literal: true

module Alibi
  class Question
    COMMENT = "#"
    HOW_TO_ANSWER = [
      "Write the answer above these lines. Lines that start with # are dropped.",
      "To stop and write nothing, leave the answer empty.",
    ].freeze
    private_constant(:COMMENT, :HOW_TO_ANSWER)

    def initialize(name, text)
      @name = name
      @text = text
      freeze
    end

    def to_s
      @name
    end

    def flag
      "--#{@name}-file"
    end

    def template
      lines = [*@text.lines, "\n", *HOW_TO_ANSWER].map(&:chomp)
      ["", *lines.map { |line| line.empty? ? COMMENT : "#{COMMENT} #{line}" }].join("\n") << "\n"
    end

    def stopped
      Stopped.new("nothing was written, since `#{@name}` has no answer: fix the code instead")
    end

    def missing(cause)
      Error.new("`#{@name}` has no answer, since #{cause}: pass #{flag} PATH, with - for standard input")
    end
  end
end
