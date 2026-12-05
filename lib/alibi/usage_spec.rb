# frozen_string_literal: true

require "ferro/usage_lib"

module Alibi
  class UsageSpec
    PATH = File.expand_path("../../alibi.usage.kdl", File.dirname(__FILE__))
    private_constant(:PATH)

    PROGRAM = "alibi"
    private_constant(:PROGRAM)

    def initialize(path: PATH, parser: Ferro::UsageLib::Parser)
      @spec = Ferro::UsageLib::Spec.parse_file(path)
      @parser = parser
      freeze
    end

    def read(arguments)
      UsageReading.new(parse(arguments)).read
    end

    def help(command = nil)
      Ferro::UsageLib::Docs::Cli.render_help(@spec, page_of(command), false)
    end

    def hint(arguments)
      command = arguments.first.to_s
      return "run #{PROGRAM} --help to see how to use #{@spec.name}" unless @spec.cmd.subcommands.key?(command)

      page = "#{PROGRAM} #{command}"
      "run #{page} --help to see how to use #{page}"
    end

    private def page_of(command)
      program = @spec.cmd
      program.subcommands.values_at(*[command].compact).first || program
    end

    private def parse(arguments)
      output = explain(arguments)
      faults = output.errors.map { |error| UsageFault.new(error).to_s }
      raise(UsageError.new(*faults)) unless faults.empty?

      output
    end

    private def explain(arguments)
      @parser.new(@spec).explain([PROGRAM, *arguments])
    rescue Ferro::UsageLib::Miette::Error => e
      raise(UsageError, e.message)
    rescue Ferro::UsageLib::Error => e
      raise(Error, "ferro-usage_lib failed to read the command line: #{e}")
    end
  end
end
