# frozen_string_literal: true

module Alibi
  class Template
    def initialize(text, answer: "", subject: "")
      @text = text
      @answer = answer
      # The subject may quote a project file, so no line break or control character in it can end its comment line.
      @subject = Escaped.new(subject).to_s
      @comment = CommentCharacter.new([answer, @subject]).to_s
      freeze
    end

    def to_s
      lines = [*subject_lines, *@text.lines, "\n", *how_to_answer].map(&:chomp)
      [@answer, *lines.map { |line| line.empty? ? @comment : "#{@comment} #{line}" }].join("\n") << "\n"
    end

    def answer(bytes)
      Answer.new(bytes, source: "the editor's file").without_comments(@comment)
    end

    private def subject_lines
      @subject.empty? ? [] : [@subject, ""]
    end

    private def how_to_answer
      [
        "Write the answer above these lines. Lines that start with #{@comment} are dropped.",
        "To stop and write nothing, leave the answer empty.",
      ]
    end
  end
end
