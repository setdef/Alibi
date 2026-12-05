# frozen_string_literal: true

module Alibi
  class Excuses
    def initialize(name = nil)
      @name = name
      @excused = {} #: Hash[Match, Array[_ToS]]
      @failures = [] #: Array[String]
      @stale = Set.new #: Set[Id]
    end

    def for(shown, id)
      name = @name
      ExcusesFor.new(self, (ListCommandLine.new(name, id: shown) if name), id)
    end

    def stale(id)
      @stale << id
      self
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
      Verdict.new(paths:, matches:, excused: @excused, failures: @failures, stale: @stale)
    end
  end
end
