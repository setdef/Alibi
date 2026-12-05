# frozen_string_literal: true

module Alibi
  class ListCommandLine
    def initialize(name, id: nil)
      @name = name
      @id = id
      freeze
    end

    def to_s
      ["alibi list", FileWord.new(@name), *(["--id", @id] if @id)].join(" ")
    end
  end
end
