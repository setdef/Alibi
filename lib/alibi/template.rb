# frozen_string_literal: true

module Alibi
  class Template
    def initialize(text, comment: "#")
      @text = text
      @comment = comment
      freeze
    end

    def to_s
      lines = [*@text.lines, "\n", *how_to_answer].map(&:chomp)
      ["", *lines.map { |line| line.empty? ? @comment : "#{@comment} #{line}" }].join("\n") << "\n"
    end

    def answer(bytes)
      Answer.new(bytes, source: "the editor's file").without_comments(@comment)
    end

    private def how_to_answer
      [
        "Write the answer above these lines. Lines that start with #{@comment} are dropped.",
        "To stop and write nothing, leave the answer empty.",
      ]
    end
  end
end
