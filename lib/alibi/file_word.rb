# frozen_string_literal: true

require "shellwords"

module Alibi
  class FileWord
    def initialize(name)
      @name = name
      freeze
    end

    def to_s
      # An option starts with a dash, and a command has no `.` or `/`, so a name with either fault is written as a path.
      plain = @name.match?(%r{[./]}) && !@name.start_with?("-")
      Shellwords.escape(plain ? @name : "./#{@name}")
    end
  end
end
