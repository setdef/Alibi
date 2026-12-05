# frozen_string_literal: true

module Alibi
  class AddCommandLine
    def initialize(name, address, given: [], windows: Gem.win_platform?)
      @name = name
      @address = address
      @given = given
      @windows = windows
      freeze
    end

    def to_s
      file = FileWord.new(@name, windows: @windows)
      ["alibi add", file, ShellWord.new(@address, windows: @windows), *@given].join(" ")
    end
  end
end
