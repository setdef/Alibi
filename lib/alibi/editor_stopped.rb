# frozen_string_literal: true

# A class loads after the classes it inherits from, and `alibi.rb` loads files in the order of their names.
require_relative("error")
require_relative("stopped")

module Alibi
  class EditorStopped < Stopped
    def initialize(program, status)
      @program = program
      @status = status
      super("nothing was written, since #{ended}")
    end

    def in_walk(address, kept)
      Stopped.new("nothing was written for #{address}, since #{ended}; #{kept}")
    end

    private def ended
      "the editor `#{@program}` ended with status #{@status}"
    end
  end
end
