# frozen_string_literal: true

require "ferro/usage_lib"

module Alibi
  class UsageFault
    TOO_MANY = Ferro::UsageLib::Error::UsageErr::VarFlagTooMany
    private_constant(:TOO_MANY)

    def initialize(error)
      @error = error
      freeze
    end

    def repeated?
      @error.is_a?(TOO_MANY)
    end

    def to_s
      return @error.message unless @error.is_a?(TOO_MANY)

      repeated = @error #: Ferro::UsageLib::Error::UsageErr::VarFlagTooMany
      "--#{repeated.name} was given #{repeated.got} times: give it once"
    end
  end
end
