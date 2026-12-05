# frozen_string_literal: true

module Alibi
  class NextQuestion < Error
    def initialize(*lines)
      @lines = lines.freeze
      super(lines.join("\n"))
    end

    def faults
      @lines.dup
    end
  end
end
