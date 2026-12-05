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
      cause = unavailable
      raise(question.missing(cause)) if cause

      @editor.answer(question)
    end

    def unavailable
      return if @terminal && @input

      @input ? "standard input isn't a terminal" : "--no-input was passed"
    end
  end
end
