# frozen_string_literal: true

module Alibi
  class LineTexts
    def initialize(texts)
      # The empty text before the first puts each line at the index of its number.
      @texts = ["", *texts].freeze
      freeze
    end

    def count
      @texts.size - 1
    end

    def text(lines)
      @texts.values_at(lines).join("\n")
    end

    def after(line)
      ((line + 1)..count).find { |each| text?(each) } || count
    end

    def before(line)
      (line - 1).downto(1).find { |each| text?(each) } || 1
    end

    private def text?(line)
      !@texts[line].to_s.strip.empty?
    end
  end
end
