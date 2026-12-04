# frozen_string_literal: true

module Alibi
  class Interactive
    def initialize(terminal:, input:, editor:)
      @terminal = terminal
      @input = input
      @editor = editor
      freeze
    end

    def answer(question)
      return @editor.answer(question) if @terminal && @input

      raise(question.missing(@input ? "standard input isn't a terminal" : "--no-input was passed"))
    end
  end
end
