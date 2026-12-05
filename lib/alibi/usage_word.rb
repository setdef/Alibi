# frozen_string_literal: true

require "ferro/usage_lib"

module Alibi
  class UsageWord
    ROLE = Ferro::UsageLib::Parse::TokenRole
    private_constant(:ROLE)

    FILE = "FILE"
    public_constant(:FILE)

    def initialize(token)
      @token = token
      freeze
    end

    def command?
      @token.roles.any?(ROLE::Command)
    end

    def separator?
      @token.roles.any?(ROLE::Separator)
    end

    def file_names
      return [to_s] if command?

      files = @token.roles.grep(ROLE::Arg) #: Array[Ferro::UsageLib::Parse::TokenRole::Arg]
      files.select { |role| role.arg.name == FILE }
        .flat_map(&:values)
    end

    def to_s
      @token.word
    end
  end
end
