# frozen_string_literal: true

module Alibi
  class Faults < Error
    def initialize(*faults)
      @faults = faults.freeze
      super(faults.join("\n"))
    end

    def faults
      @faults.dup
    end
  end
end
