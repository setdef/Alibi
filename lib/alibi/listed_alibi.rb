# frozen_string_literal: true

module Alibi
  class ListedAlibi
    INDENT = "  "
    private_constant(:INDENT)

    def initialize(id, path, snippet, answers)
      @id = id
      @path = path
      @snippet = snippet
      @answers = answers
      freeze
    end

    def heading
      "alibi #{@id} #{@path}"
    end

    def lines
      answered = @answers.flat_map { |question, lines| ["#{question}:", *lines] }
      [heading, *[*@snippet, *answered].map { |line| "#{INDENT}#{line}" }]
    end
  end
end
