# frozen_string_literal: true

module Alibi
  class Excuses
    def initialize(name = nil)
      @name = name
      @excused = {} #: Hash[Match, Array[_ToS]]
      @failures = [] #: Array[String]
    end

    def for(shown)
      name = @name
      ExcusesFor.new(self, (ListCommandLine.new(name, id: shown) if name))
    end

    def excused(match, alibi)
      (@excused[match] ||= []) << alibi
      self
    end

    def failed(failure)
      @failures << failure
      self
    end

    def verdict(paths:, matches:)
      Verdict.new(paths:, matches:, excused: @excused, failures: @failures)
    end
  end
end
