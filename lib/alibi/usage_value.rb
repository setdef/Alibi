# frozen_string_literal: true

require "ferro/usage_lib"

module Alibi
  class UsageValue
    def initialize(value)
      @value = value
      freeze
    end

    def to_a
      @value.try_as_multi_string || [@value.try_as_string].compact
    end
  end
end
