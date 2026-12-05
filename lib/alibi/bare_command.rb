# frozen_string_literal: true

module Alibi
  class BareCommand < StandardError
    def initialize(command)
      @command = command
      super("#{command} needs arguments, and the command line has none")
    end

    def explain_to(err, usage_spec, _arguments)
      # The page says how to use the command, so it has no fault before it and no hint after it.
      err.puts(usage_spec.help(@command))
    end
  end
end
