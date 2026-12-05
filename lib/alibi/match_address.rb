# frozen_string_literal: true

module Alibi
  class MatchAddress
    FORM = /\A(?<path>.+?):(?<line>[1-9][0-9]*)(?::(?<column>[1-9][0-9]*))?\z/
    private_constant(:FORM)

    def initialize(text)
      @text = text
      # A path may hold a colon, so the line and the column are the numbers at the end.
      path, line, column = FORM.match(text)&.captures
      @line = line && "#{path}:#{line}"
      @path = path.to_s
      @column = column
      freeze
    end

    def refusal
      return malformed unless @line

      path = ProjectPath.new(@path).refusal
      "the match address #{@text} has a path that #{path}" if path
    end

    def file_in(project)
      project.file(@path)
    end

    def line
      @line.to_s
    end

    def picks?(match)
      !@column || match.address == @text
    end

    def to_s
      @text
    end

    private def malformed
      "#{@text} isn't a match address: write the path and the line where the match starts, as the check prints " \
        "them, such as lib/invoice.rb:2, and its column after another colon when several start on that line"
    end
  end
end
