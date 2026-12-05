# frozen_string_literal: true

require "shellwords"

module Alibi
  class IdWord
    DIGITS = /\A\h{7,64}\z/
    private_constant(:DIGITS)

    def initialize(digits, identified)
      @digits = digits
      # The distinct IDs it starts, each with the digits that a list shows for it.
      @candidates = {} #: Hash[Id, String]
      if well_formed?
        identified.each { |id, shown, _listed| @candidates[id] ||= shown if id.start_with?(digits) }
      end
      freeze
    end

    def picks
      @candidates.one? ? @candidates.keys : []
    end

    def fault(name)
      return malformed(name) unless well_formed?
      return missing(name) if @candidates.empty?

      several(name) unless @candidates.one?
    end

    private def well_formed?
      DIGITS.match?(@digits)
    end

    private def malformed(name)
      "#{name}: #{@digits.inspect} isn't the start of an ID: write 7 to 64 hexadecimal digits, as alibi list shows them"
    end

    private def missing(name)
      "#{name}: no alibi has an ID that starts with #{@digits}: run alibi list #{Shellwords.escape(name)} to see the " \
        "ID of each"
    end

    private def several(name)
      shown = @candidates.values
      "#{name}: #{@digits} starts the IDs of #{shown.size} alibis, #{Series.new(shown)}: write more of the ID you mean"
    end
  end
end
