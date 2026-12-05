# frozen_string_literal: true

module Alibi
  class Unwalkable < Error
    def initialize(name, count, first, cause, windows: Gem.win_platform?)
      matches = Count.new(count, "match", "matches")
      how = (count == 1) ? "add it" : "add them one at a time, starting with the first"
      super(
        "alibi add walks each match with no alibi only at a terminal, and #{cause}: " \
          "#{FileWord.new(name, windows:)} has #{matches} with no alibi, so #{how}: " \
          "#{AddCommandLine.new(name, first, windows:)}"
      )
    end
  end
end
