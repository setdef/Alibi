# frozen_string_literal: true

module Alibi
  class HelpAnywhere
    HELP = /\A--help(=|\z)/
    VERSION = /\A--version(=|\z)/
    private_constant(:HELP, :VERSION)

    def initialize(arguments)
      @arguments = arguments
      @options = arguments.take_while { |word| word != "--" }
      freeze
    end

    def arguments
      # usage-lib would refuse a faulty command line first, which is when someone most needs the help.
      return @arguments if @options.none?(HELP)

      [*command, "--help", *version]
    end

    private def command
      @options.first(1) & ParsedCommandLine::COMMANDS
    end

    private def version
      (command.empty? && @options.any?(VERSION)) ? ["--version"] : []
    end
  end
end
