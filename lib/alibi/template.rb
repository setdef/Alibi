# frozen_string_literal: true

module Alibi
  class Template
    def initialize(text, comment: "#", answer: "", subject: "")
      @text = text
      @comment = comment
      @answer = answer
      @subject = subject
      freeze
    end

    def to_s
      lines = [*shown_subject, *@text.lines, "\n", *how_to_answer].map(&:chomp)
      [@answer, *lines.map { |line| line.empty? ? @comment : "#{@comment} #{line}" }].join("\n") << "\n"
    end

    def answer(bytes)
      Answer.new(bytes, source: "the editor's file").without_comments(@comment)
    end

    private def shown_subject
      # The subject may quote a project file, so no line break or control character in it can end its comment line.
      @subject.empty? ? [] : [Escaped.new(@subject).to_s, ""]
    end

    private def how_to_answer
      [
        "Write the answer above these lines. Lines that start with #{@comment} are dropped.",
        "To stop and write nothing, leave the answer empty.",
      ]
    end
  end
end
