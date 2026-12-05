# frozen_string_literal: true

module Alibi
  class Example
    COMMENT = %r{\A// ?}
    private_constant(:COMMENT)

    def initialize(name, text)
      @name = name
      @text = text
      nodes = AlibiFile::Nodes.new(AlibiFile::KdlReader.new(text).nodes.map { |node| AlibiFile::Node.new(node) })
      Formats.example.vet(nodes, "an example")
      @glob = Glob.new(nodes.string(:files))
      @pattern = Pattern.new(nodes.string(:pattern))
      freeze
    end

    def glob
      @glob.to_s
    end

    def pattern
      @pattern.source
    end

    def has?(glob, pattern)
      [glob, pattern] == [self.glob, self.pattern]
    end

    def about
      opening = @text.lines.take_while { |line| line.start_with?("//") }
      comment = opening.map { |line| line.sub(COMMENT, "") }
      Answer.new(comment.join, source: "the example #{@name}").to_s
    end
  end
end
