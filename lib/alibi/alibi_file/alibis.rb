# frozen_string_literal: true

module Alibi
  class AlibiFile
    class Alibis
      include Enumerable

      SHARED = "share a reason, whitespace aside: give each its own, since a reason argues for one place"
      private_constant(:SHARED)

      def initialize(alibis)
        @alibis = alibis
        @ids = Ids.new(alibis.map(&:id))
        freeze
        shared = alibis.map(&:reasoned).group_by(&:first).values.find { |group| group.size > 1 }
        return unless shared

        names = Series.new(shared.map { |_reason, alibi| alibi.located(@ids) })
        raise(Error, "#{names} #{SHARED}")
      end

      def each(&)
        @alibis.each(&)
      end

      def listing
        @alibis.map { |alibi| alibi.listing(@ids) }
      end

      def claim(files, excuses)
        @alibis.each { |alibi| alibi.claim(files, excuses, @ids) }
        excuses
      end
    end
  end
end
