# frozen_string_literal: true

module Alibi
  class Removal
    def initialize(alibi_file, ids)
      @alibi_file = alibi_file
      @ids = ids
      freeze
    end

    def alibi_file
      @alibi_file.removing(@ids)
    end

    def said
      names = shown
      "the #{(names.size == 1) ? 'alibi' : 'alibis'} #{Series.new(names)}"
    end

    private def shown
      tally = @alibi_file.listed_among(@ids).map(&:first).tally
      tally.map { |digits, count| (count == 1) ? digits : "#{digits} (#{shared(count)})" }
    end

    private def shared(count)
      "#{count} alibis share it, so all of them are removed"
    end
  end
end
