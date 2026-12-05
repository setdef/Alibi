# frozen_string_literal: true

module Alibi
  class Example
    COMMENT = %r{\A// ?}
    private_constant(:COMMENT)

    def initialize(name, text)
      @name = name
      @text = text
      @alibi_file = AlibiFile.parse(text)
      freeze
    end

    def glob
      @alibi_file.values.text(:files).to_s
    end

    def pattern
      @alibi_file.values.text(:pattern).to_s
    end

    def about
      opening = @text.lines.take_while { |line| line.start_with?("//") }
      comment = opening.map { |line| line.sub(COMMENT, "") }
      Answer.new(comment.join, source: "the example #{@name}").to_s
    end
  end
end
