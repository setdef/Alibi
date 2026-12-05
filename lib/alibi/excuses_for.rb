# frozen_string_literal: true

module Alibi
  class ExcusesFor
    def initialize(excuses, command)
      @excuses = excuses
      @command = command
      freeze
    end

    def excused(match, alibi)
      @excuses.excused(match, alibi)
      self
    end

    def failed(failure)
      @excuses.failed(@command ? "#{failure}; to see it, run #{@command}" : failure)
      self
    end
  end
end
