# frozen_string_literal: true

module Alibi
  module TakesAnswers
    def option(name)
      @parsed.values(name).first
    end

    def input?
      !@parsed.flag?("no-input")
    end
  end
end
