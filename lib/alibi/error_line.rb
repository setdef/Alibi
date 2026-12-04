# frozen_string_literal: true

module Alibi
  class ErrorLine
    def initialize(message)
      @message = message
      freeze
    end

    def write(err)
      err.puts("alibi: #{Escaped.new(@message)}")
    end
  end
end
