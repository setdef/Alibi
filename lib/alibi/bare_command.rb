# frozen_string_literal: true

module Alibi
  class BareCommand < StandardError
    def initialize(command)
      @command = command
      super("#{command} needs arguments, and the command line has none")
    end

    def explain_to(err, usage_spec, _arguments)
      err.puts(usage_spec.help(@command))
    end
  end
end
