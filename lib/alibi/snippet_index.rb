# frozen_string_literal: true

module Alibi
  class SnippetIndex
    def initialize(text)
      @numbers = {} #: Hash[String, Integer]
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
      searches = snippets.uniq.filter_map { |snippet| snippet.search(@numbers) }
      searches.group_by(&:size).each { |size, same| scan(size, same) }
      searches
    end

    private def scan(size, searches)
      by_fingerprint = searches.group_by(&:fingerprint)
      (0..(@lines.size - size)).each { |start| offer(by_fingerprint[@hashes.of(start, size)], start) }
    end

    private def offer(searches, start)
      searches&.each { |search| search.offer(@lines, start) }
    end
  end
end
