# frozen_string_literal: true

module Alibi
  class AlibiList
    def initialize(files)
      @files = files.compact
      @unread = files.count(nil)
      @headed = @files.size > 1
      freeze
    end

    def write(out)
      out.puts(lines)
      @unread
    end

    def lines
      separated = blocks.each_with_index.flat_map { |block, index| index.zero? ? block : ["", *block] }
      separated.map { |line| Escaped.new(line).to_s }
    end

    private def blocks
      @files.flat_map do |(name, file)|
        listing = file.listing
        @headed ? headed(name, listing) : listing
      end
    end

    private def headed(name, listing)
      first, *others = listing
      first ? [[name, *first], *others] : [[name]]
    end
  end
end
