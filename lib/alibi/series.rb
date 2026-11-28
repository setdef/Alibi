# frozen_string_literal: true

module Alibi
  class Series
    def initialize(items)
      @items = items.map(&:to_s)
      freeze
    end

    def to_s
      *leading, last = @items
      return "#{leading.join(', ')}, and #{last}" if leading.size > 1

      @items.join(" and ")
    end
  end
end
