# frozen_string_literal: true

module Alibi
  class Error < StandardError
    def faults
      [message]
    end
  end
end
