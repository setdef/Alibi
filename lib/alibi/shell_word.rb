# frozen_string_literal: true

require "shellwords"

module Alibi
  class ShellWord
    PLAIN = %r{\A[A-Za-z0-9_\-.:+/]+\z}
    private_constant(:PLAIN)

    def initialize(text, windows: Gem.win_platform?)
      @text = text
      @windows = windows
      freeze
    end

    def to_s
      return Shellwords.escape(@text) unless @windows

      # PowerShell and cmd.exe read a backslash as part of a path, not as the escape that Shellwords writes, and both
      # read double quotes as one word. A backslash puts a word in quotes too, since bash on Windows reads a bare one
      # as an escape.
      PLAIN.match?(@text) ? @text : %("#{@text}")
    end
  end
end
