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

    def places(snippet)
      places_of([snippet])[snippet]
    end

    def places_of(snippets)
      found = searched(snippets).to_h(&:found)
      snippets.to_h { |snippet| [snippet, found.fetch(snippet, [])] }
    end

    private def searched(snippets)
      # A snippet with a line the file doesn't have has no search, since it can't occur.
      searches = snippets.uniq.filter_map { |snippet| snippet.search(@numbers) }
      # Each size of snippet hashes every run of that many lines once, so a file costs
      # its lines for each size, and a snippet costs its own length.
      searches.group_by(&:size).each { |size, same| scan(size, same) }
      searches
    end

    private def scan(size, searches)
      # Only the runs that hash as a snippet does can be the snippet, so the pass keeps
      # those and nothing of the rest: memory for the snippets, not for the file's runs.
      by_fingerprint = searches.group_by(&:fingerprint)
      (0..(@lines.size - size)).each { |start| offer(by_fingerprint[@hashes.of(start, size)], start) }
    end

    private def offer(searches, start)
      searches&.each { |search| search.offer(@lines, start) }
    end
  end
end
