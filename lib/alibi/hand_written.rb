# frozen_string_literal: true

module Alibi
  class HandWritten
    def initialize(name, examples = [])
      @name = name
      @examples = examples
      freeze
    end

    def to_s
      file = FileWord.new(@name)
      "was written by hand, and Alibi reads only an alibi file that it wrote and sealed: move it aside, run " \
        "#{creating(file)}, then run alibi add #{file}, which walks each match"
    end

    private def creating(file)
      return "alibi init #{file} --files=GLOB --pattern=REGEX with its glob and pattern" if @examples.empty?

      "alibi init #{file} --example #{@examples.first}"
    end
  end
end
