# frozen_string_literal: true

module Alibi
  class Advice
    UNNAMED = "remove it, or bring its path and snippet up to date"
    private_constant(:UNNAMED)

    def initialize(name)
      @name = name
      freeze
    end

    def to_s
      # An edit by hand breaks the seal of an alibi file, so each of its alibis comes from alibi add.
      "fix the code, or run alibi add #{FileWord.new(@name.to_s)} PATH:LINE for each match with no alibi"
    end

    def stale(shown)
      # Without a name for the alibi file, no command line can name it.
      name = @name
      return UNNAMED unless name

      file = FileWord.new(name)
      "run alibi remove #{file} #{shown}, and, if its match is still there, alibi add #{file} PATH:LINE for it"
    end

    def listing(shown)
      name = @name
      ListCommandLine.new(name, id: shown) if name
    end
  end
end
