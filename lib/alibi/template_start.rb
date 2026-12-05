# frozen_string_literal: true

module Alibi
  class TemplateStart
    def initialize(answer: "", subject: "")
      @answer = answer
      @subject = subject
      freeze
    end

    def template(text)
      Template.new(text, answer: @answer, subject: @subject)
    end
  end
end
