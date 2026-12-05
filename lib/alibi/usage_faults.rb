# frozen_string_literal: true

module Alibi
  class UsageFaults
    def initialize(errors)
      @faults = errors.map { |error| UsageFault.new(error) }
      freeze
    end

    def refuse(parsed)
      return if @faults.empty?

      # Help added to the end of any command line is help, as clig.dev asks, so a flag given twice doesn't stop it.
      return if parsed.flag?("help") && @faults.all?(&:repeated?)

      raise(UsageError.new(*@faults.map(&:to_s)))
    end
  end
end
