# frozen_string_literal: true

module Alibi
  class FormatNode
    def initialize(name, hint)
      @name = name
      @hint = hint
      freeze
    end

    def pair
      [@name, @hint]
    end

    def vet(nodes)
      nodes.once(@name, @hint)
    end
  end
end
