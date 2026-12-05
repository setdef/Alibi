# frozen_string_literal: true

module Alibi
  class AlibiFile
    class Claims
      def initialize(alibis, ids)
        @alibis = alibis
        @ids = ids
        freeze
      end

      def verdict(files, matches, excuses)
        checked = CheckedFiles.new(files, matches, @alibis)
        @alibis.each { |alibi| alibi.claim(checked, excuses, @ids) }
        excuses.verdict(paths: files.keys, matches: matches.values.flat_map(&:itself))
      end
    end
  end
end
