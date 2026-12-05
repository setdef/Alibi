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

      def values
        @alibis.map { |alibi| alibi.values(@ids) }
      end

      def values_of(alibi)
        _path, values = alibi.values(@ids)
        values
      end

      def listed
        @alibis.map { |alibi| alibi.listed(@ids) }
      end

      def identified
        @alibis.map do |alibi|
          id = alibi.id
          [id, @ids.name(id), alibi.listed(@ids)]
        end
      end

      def claim(files, excuses)
        @alibis.each { |alibi| alibi.claim(files, excuses, @ids) }
        excuses
      end
    end
  end
end
