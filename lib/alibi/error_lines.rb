# frozen_string_literal: true

module Alibi
  class ErrorLines
    def initialize(faults)
      @faults = faults.uniq
      freeze
    end

    def write(err)
      @faults.each { |fault| ErrorLine.new(fault).write(err) }
    end
  end
end
