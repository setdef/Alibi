# frozen_string_literal: true

module Alibi
  class NodeValues
    def initialize(texts, numbers = {})
      @texts = texts
      @numbers = numbers
      freeze
    end

    def text(name)
      @texts[name]
    end

    def number(name)
      @numbers[name]
    end
  end
end
