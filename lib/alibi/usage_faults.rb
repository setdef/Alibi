# frozen_string_literal: true

module Alibi
  class UsageFaults
    def initialize(errors)
      @faults = errors.map { |error| UsageFault.new(error) }
      freeze
    end

    def refuse
      raise(UsageError.new(*@faults.map(&:to_s))) unless @faults.empty?
    end
  end
end
