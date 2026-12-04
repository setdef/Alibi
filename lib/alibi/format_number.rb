# frozen_string_literal: true

module Alibi
  class FormatNumber
    def initialize(name, hint)
      @name = name
      @hint = hint
      freeze
    end

    def pair
      [@name, @hint]
    end

    def vet(nodes)
      nodes.at_most_once(@name)
    end
  end
end
