# frozen_string_literal: true

module Alibi
  class Ids
    def initialize(ids)
      @distinct = ids.uniq
      @lengths = Hash.new(Id::SHORT) #: Hash[Id, Integer]
      lengthen(@distinct, Id::SHORT)
      freeze
    end

    def name(id)
      id.prefix(@lengths[id])
    end

    def starting(digits)
      started = @distinct.select { |id| id.start_with?(digits) }
      started.to_h { |id| [id, name(id)] }
    end

    private def lengthen(ids, length)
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
