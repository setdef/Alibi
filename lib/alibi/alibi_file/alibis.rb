# frozen_string_literal: true

module Alibi
  class AlibiFile
    class Alibis
      include Enumerable

      SHARED = "share a reason, whitespace aside: give each its own, since a reason argues for one place"
      private_constant(:SHARED)

      def initialize(alibis)
        @alibis = alibis
        freeze
        shared = alibis.map(&:reasoned).group_by(&:first).values.find { |group| group.size > 1 }
        return unless shared

        names = Series.new(shared.map { |_reason, alibi| alibi.located })
        raise(Error, "#{names} #{SHARED}")
      end

      def each(&)
        @alibis.each(&)
      end

      def claim(files, excuses)
        @alibis.each { |alibi| alibi.claim(files, excuses) }
        excuses
      end
    end
  end
end
