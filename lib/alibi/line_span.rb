# frozen_string_literal: true

module Alibi
  class LineSpan
    def initialize(lines)
      @first = lines.begin
      @last = lines.end
      freeze
    end

    def to_s
      (@first == @last) ? "line #{@first}" : "lines #{@first} to #{@last}"
    end
  end
end
