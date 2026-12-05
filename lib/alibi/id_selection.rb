# frozen_string_literal: true

module Alibi
  class IdSelection
    def initialize(alibi_file, written)
      @alibi_file = alibi_file
      @starts = Set.new(written).map { |digits| IdStart.new(digits, alibi_file) }
      @unrestricted = written.empty?
      freeze
    end

    def listed
      return @alibi_file.listed if @unrestricted

      @alibi_file.listed_among(picked)
    end

    def picked
      Set.new(@starts.flat_map(&:picks))
    end

    def refuse(name)
      faults = faults(name)
      # One ID start that picks no alibi stops a command that writes, since a person who wrote it didn't mean the others
      # alone.
      raise(Faults.new(*faults)) unless faults.empty?

      self
    end

    def one(name)
      # Without a fault, the one ID start picks one Id.
      id = refuse(name).picked.first #: Id
      return id if @alibi_file.listed_among(Set.new([id])).one?

      raise(Error, shared(id, name))
    end

    def faults(name)
      @starts.filter_map { |start| start.fault(name) }
    end

    private def shared(id, name)
      # Alibis that share an Id are shown with its first seven digits, since no more digits tell them apart.
      count = @alibi_file.listed_among(Set.new([id])).size
      "#{count} alibis in #{name} share the ID #{id}, so no command can tell them apart: take them out with " \
        "alibi remove #{FileWord.new(name)} #{id}, and write the alibi again with alibi add"
    end
  end
end
