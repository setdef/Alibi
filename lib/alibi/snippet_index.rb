# frozen_string_literal: true

module Alibi
  class SnippetIndex
    def initialize(text)
      @numbers = {} #: Hash[String, Integer]
      # Each distinct line, without its indent, gets a number, so comparing two
      # lines costs the same however long they are.
      @lines = text.each_line(chomp: true).map { |line| @numbers[line.lstrip] ||= @numbers.size }
      @hashes = RollingHash.new(@lines)
      freeze
    end

    def places(lines)
      places_of([lines]).fetch(lines)
    end

    def places_of(runs)
      found = runs.to_h { |lines| [lines, []] } #: Hash[Array[String], Array[Integer]]
      # Each size of snippet hashes every run of that many lines once, so a file costs
      # its lines for each size, and a snippet costs its own length.
      numbered(runs).group_by { |_, numbers| numbers.size }.each { |size, sought| scan(size, sought, found) }
      found
    end

    private def numbered(runs)
      # A line the file doesn't have can't be part of a place in it, and no lines
      # are nowhere.
      runs.uniq.filter_map do |lines|
        numbers = lines.filter_map { |line| @numbers[line] }
        [lines, numbers] if numbers.size == lines.size && !numbers.empty?
      end
    end

    private def scan(size, sought, found)
      # Only the runs that hash as a snippet does can be the snippet, so the pass keeps
      # those and nothing of the rest: memory for the snippets, not for the file's runs.
      by_hash = sought.group_by { |_, numbers| RollingHash.new(numbers).of(0, size) }
      (0..(@lines.size - size)).each do |start|
        by_hash[@hashes.of(start, size)]&.each { |lines, numbers| place(found.fetch(lines), start, numbers) }
      end
    end

    private def place(places, start, numbers)
      # Runs of lines that differ can share a hash, so each one is compared in full,
      # and the first two equal ones are all an ambiguous alibi's message needs.
      places << start.succ if places.size < 2 && @lines[start, numbers.size] == numbers
    end
  end
end
