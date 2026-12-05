# frozen_string_literal: true

module Alibi
  class PickedMatch
    def initialize(address, name)
      @address = address
      @name = name
      freeze
    end

    def in(verdict)
      match = one_of(verdict.starting_on(@address.line))
      alibis = verdict.alibis_of(match)
      raise(Error, excused(alibis)) unless alibis.empty?

      match
    end

    private def one_of(starting)
      raise(Error, nowhere) if starting.empty?

      only(starting.select { |match| @address.picks?(match) }, starting)
    end

    private def only(picked, starting)
      raise(Error, elsewhere(starting)) if picked.empty?
      raise(Error, several(picked)) unless picked.one?

      picked.first
    end

    private def nowhere
      "no match starts on #{@address.line}: run alibi #{FileWord.new(@name)} to see where each match with no " \
        "alibi starts"
    end

    private def elsewhere(starting)
      "no match starts at #{@address}: the matches on #{@address.line} start at #{Series.new(starting.map(&:address))}"
    end

    private def several(picked)
      "several matches start on #{@address.line}, at #{Series.new(picked.map(&:address))}: name the one you mean " \
        "with its column"
    end

    private def excused(alibis)
      "the match at #{@address} has an alibi already, #{Series.new(alibis)}: run alibi list #{FileWord.new(@name)} " \
        "to read it"
    end
  end
end
