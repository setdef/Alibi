# frozen_string_literal: true

module Alibi
  class Series
    def initialize(items, conjunction: "and")
      @items = items.map(&:to_s)
      @conjunction = conjunction
      freeze
    end

    def to_s
      *leading, last = @items
      return "#{leading.join(', ')}, #{@conjunction} #{last}" if leading.size > 1

      @items.join(" #{@conjunction} ")
    end
  end
end
