# frozen_string_literal: true

module Alibi
  class HandWritten
    def initialize(name)
      @name = name
      freeze
    end

    def to_s
      file = FileWord.new(@name)
      "was written by hand, which Alibi no longer reads: move it aside, run alibi init #{file} --files GLOB " \
        "--pattern REGEX with its glob and pattern, then run alibi add #{file}, which walks each match"
    end
  end
end
