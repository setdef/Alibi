# frozen_string_literal: true

module Alibi
  class Braces
    MOST = 256
    private_constant(:MOST)

    def initialize(text)
      @text = text
      freeze
    end

    def expansions
      Groups.new(@text).globs
    end

    def refusal
      count = expansions
      return if count <= MOST

      "has braces that stand for #{count} globs, which Alibi tries against every path one by one: write braces " \
        "that stand for at most #{MOST}"
    end
  end
end
