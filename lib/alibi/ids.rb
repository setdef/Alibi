# frozen_string_literal: true

module Alibi
  class Ids
    def initialize(ids)
      @lengths = Hash.new(Id::SHORT) #: Hash[Id, Integer]
      lengthen(ids.uniq, Id::SHORT)
      freeze
    end

    def name(id)
      id.prefix(@lengths[id])
    end

    private def lengthen(ids, length)
      # Only the ids that agree on their first digits go on to one more, so an alibi file with many alibis costs
      # little more than one with few.
      groups = ids.group_by { |id| id.prefix(length) }
      groups.each_value do |group|
        if group.one?
          @lengths[group.first] = length
        else
          lengthen(group, length + 1)
        end
      end
    end
  end
end
