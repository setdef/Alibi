# frozen_string_literal: true

require "shellwords"

module Alibi
  class ListCommand
    def initialize(name, id: nil)
      @name = name
      @id = id
      freeze
    end

    def to_s
      ["alibi list", path, *(["--id", @id] if @id)].join(" ")
    end

    private def path
      # An option starts with a dash, and a command has no `.` or `/`, so a name with either fault is written as a path.
      plain = @name.match?(%r{[./]}) && !@name.start_with?("-")
      Shellwords.escape(plain ? @name : "./#{@name}")
    end
  end
end
