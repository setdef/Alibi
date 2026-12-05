# frozen_string_literal: true

require "shellwords"

module Alibi
  class FileWord
    PLAIN = %r{\A[A-Za-z0-9_\-.:+/]+\z}
    private_constant(:PLAIN)

    def initialize(name, windows: Gem.win_platform?)
      @name = name
      @windows = windows
      freeze
    end

    def to_s
      return Shellwords.escape(path) unless @windows

      # PowerShell and cmd.exe read a backslash as part of a path, not as the escape that Shellwords writes, and both
      # read double quotes as one word. A backslash puts a name in quotes too, since bash on Windows reads a bare one
      # as an escape.
      PLAIN.match?(path) ? path : %("#{path}")
    end

    private def path
      # An option starts with a dash, and a command has no `.` or `/`, so a name with either fault is written as a path.
      plain = @name.match?(%r{[./]}) && !@name.start_with?("-")
      plain ? @name : "./#{@name}"
    end
  end
end
