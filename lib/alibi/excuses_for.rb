# frozen_string_literal: true

module Alibi
  class ExcusesFor
    def initialize(excuses, command_line)
      @excuses = excuses
      @command_line = command_line
      freeze
    end

    def excused(match, alibi)
      @excuses.excused(match, alibi)
      self
    end

    def failed(failure)
      @excuses.failed(@command_line ? "#{failure}; to see it, run #{@command_line}" : failure)
      self
    end
  end
end
