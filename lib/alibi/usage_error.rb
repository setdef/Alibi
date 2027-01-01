# frozen_string_literal: true

module Alibi
  class UsageError < StandardError
    def initialize(*faults)
      @faults = faults.freeze
      super(faults.join("\n"))
    end

    def faults
      @faults.dup
    end

    def explain_to(err, usage_spec, arguments)
      # The hint goes last, since people read the end of the output first.
      ErrorLines.new(faults + [usage_spec.hint(arguments)]).write(err)
    end
  end
end
