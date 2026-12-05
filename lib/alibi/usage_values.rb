# frozen_string_literal: true

module Alibi
  class UsageValues
    def initialize(output)
      @output = output
      freeze
    end

    def to_h
      flags = @output.flags.to_h { |flag, value| [flag.name.to_sym, UsageValue.new(value).to_a] }
      flags.merge(arguments)
    end

    private def arguments
      # An argument that names no alibi file, such as the match address of `add`, is a value by its name, as a flag is.
      by_name = @output.args.to_h { |arg, value| [arg.name, value] }
      by_name.except(UsageWord::FILE).to_h { |name, value| [name.downcase.to_sym, UsageValue.new(value).to_a] }
    end
  end
end
