# frozen_string_literal: true

module Alibi
  class AlibiFile
    class Alibis
      include Enumerable

      def initialize(alibis)
        @alibis = alibis
        @ids = Ids.new(alibis.map(&:id))
        freeze
        Reasons.new(alibis).refuse_shared(@ids)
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
        list(@alibis)
      end

      def listed_among(ids)
        list(@alibis.select { |alibi| ids.include?(alibi.id) })
      end

      def ids_starting(digits)
        @ids.starting(digits)
      end

      def claim(files, excuses)
        @alibis.each { |alibi| alibi.claim(files, excuses, @ids) }
        excuses
      end

      private def list(alibis)
        alibis.map { |alibi| alibi.listed(@ids) }
      end
    end
  end
end
