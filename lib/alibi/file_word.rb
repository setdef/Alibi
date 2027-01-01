# frozen_string_literal: true

module Alibi
  class FileWord
    def initialize(name, windows: Gem.win_platform?)
      @name = name
      @windows = windows
      freeze
    end

    def to_s
      ShellWord.new(path, windows: @windows).to_s
    end

    private def path
      plain = @name.match?(%r{[./]}) && !@name.start_with?("-")
      plain ? @name : "./#{@name}"
    end
  end
end
