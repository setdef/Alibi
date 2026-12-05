# frozen_string_literal: true

module Alibi
  class Advice
    def initialize(alibi_file, name)
      @alibi_file = alibi_file
      @name = name
      freeze
    end

    def to_s
      "fix the code, or #{excuse} for each match with no alibi"
    end

    private def excuse
      # An edit by hand breaks the seal of an alibi file that Alibi wrote, so each of its alibis comes from alibi add,
      # which refuses an alibi file written by hand.
      @alibi_file.by_hand? ? "write an alibi" : "run alibi add #{FileWord.new(@name)} PATH:LINE"
    end
  end
end
