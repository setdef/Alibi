# frozen_string_literal: true

module Alibi
  class ProjectPath
    ABSOLUTE = %r{\A(?:[/\\~]|[A-Za-z]:)}
    SEPARATOR = %r{[/\\]}
    private_constant(:ABSOLUTE, :SEPARATOR)

    def initialize(text)
      @text = text
      freeze
    end

    def refusal
      # An alibi file gets the same verdict on every system, so Alibi refuses
      # a root, a share, a drive, or a home folder on all of them.
      return "is absolute: write it from the folder where Alibi runs" if ABSOLUTE.match?(@text)
      return "has a \"..\" segment: keep it inside the folder where Alibi runs" if @text.split(SEPARATOR).include?("..")

      # File.fnmatch? raises ArgumentError on one, and no path holds one.
      "has a null character: remove it" if @text.include?("\0")
    end
  end
end
