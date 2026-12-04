# frozen_string_literal: true

module Alibi
  class IdSelection
    def initialize(alibi_file, words)
      @identified = alibi_file.identified
      @words = Set.new(words).map { |digits| IdWord.new(digits, @identified) }
      freeze
    end

    def listed
      picked = Set.new(@words.flat_map(&:picks))
      @identified.filter_map { |id, _shown, listed| listed if picked.include?(id) }
    end

    def faults(name)
      @words.filter_map { |word| word.fault(name) }
    end
  end
end
