# frozen_string_literal: true

module Alibi
  class Reasons
    SHARED = "share a reason, whitespace aside: give each its own, since a reason argues for one place"
    private_constant(:SHARED)

    def initialize(alibis)
      @alibis = alibis
      freeze
    end

    def refuse_shared(ids)
      shared = @alibis.map(&:reasoned).group_by(&:first).values.find { |group| group.size > 1 }
      return unless shared

      raise(Error, "#{Series.new(shared.map { |_reason, alibi| alibi.located(ids) })} #{SHARED}")
    end
  end
end
