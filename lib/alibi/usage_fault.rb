# frozen_string_literal: true

module Alibi
  class UsageFault
    def initialize(error)
      @error = error
      freeze
    end

    def to_s
      error = @error
      case error
      when Ferro::UsageLib::Error::UsageErr::VarFlagTooMany
        "--#{error.name} was given #{error.got} times: give it once"
      else
        error.message
      end
    end
  end
end
