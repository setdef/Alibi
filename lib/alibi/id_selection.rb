# frozen_string_literal: true

module Alibi
  class IdSelection
    def initialize(alibi_file, written)
      @alibi_file = alibi_file
      @starts = Set.new(written).map { |digits| IdStart.new(digits, alibi_file) }
      @unrestricted = written.empty?
      freeze
    end

    def listed
      return @alibi_file.listed if @unrestricted

      @alibi_file.listed_among(picked)
    end

    def picked
      Set.new(@starts.flat_map(&:picks))
    end

    def faults(name)
      @starts.filter_map { |start| start.fault(name) }
    end
  end
end
