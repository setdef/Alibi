# frozen_string_literal: true

module Alibi
  class Advice
    BY_HAND = "remove it, or bring its path and snippet up to date"
    private_constant(:BY_HAND)

    def initialize(alibi_file, name)
      @alibi_file = alibi_file
      @name = name
      freeze
    end

    def to_s
      "fix the code, or #{excuse} for each match with no alibi"
    end

    def stale(shown)
      # Without a name for the alibi file, no command line can name it, so the advice is the one for a file by hand.
      name = @name
      return BY_HAND if !name || @alibi_file.by_hand?

      file = FileWord.new(name)
      "run alibi remove #{file} #{shown}, and, if its match is still there, alibi add #{file} PATH:LINE for it"
    end

    def listing(shown)
      name = @name
      ListCommandLine.new(name, id: shown) if name
    end

    private def excuse
      # An edit by hand breaks the seal of an alibi file that Alibi wrote, so each of its alibis comes from alibi add,
      # which refuses an alibi file written by hand.
      @alibi_file.by_hand? ? "write an alibi" : "run alibi add #{FileWord.new(@name.to_s)} PATH:LINE"
    end
  end
end
