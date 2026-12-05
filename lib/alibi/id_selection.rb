# frozen_string_literal: true

module Alibi
  class IdSelection
    def initialize(alibi_file, words)
      @alibi_file = alibi_file
      @words = Set.new(words).map { |digits| IdWord.new(digits, alibi_file) }
      @unrestricted = words.empty?
      freeze
    end

    def listed
      return @alibi_file.listed if @unrestricted

      @alibi_file.listed_among(Set.new(@words.flat_map(&:picks)))
    end

    def faults(name)
      @words.filter_map { |word| word.fault(name) }
    end
  end
end
