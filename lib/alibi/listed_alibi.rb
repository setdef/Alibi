# frozen_string_literal: true

module Alibi
  class ListedAlibi
    INDENT = "  "
    private_constant(:INDENT)

    def initialize(id, path, snippet, reason)
      @id = id
      @path = path
      @snippet = snippet
      @reason = reason
      freeze
    end

    def lines
      ["alibi #{@id} #{@path}", *[*@snippet, "reason:", *@reason].map { |line| "#{INDENT}#{line}" }]
    end
  end
end
