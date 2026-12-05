# frozen_string_literal: true

module Alibi
  class LineTexts
    NO_TEXT_AFTER = "no alibi can excuse the match that ends on a blank line with no line of text after it: a " \
      "snippet ends on a line of text, so fix the code so that the match no longer ends there"
    private_constant(:NO_TEXT_AFTER)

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

    def closed(lines)
      # A snippet drops the blank lines that end it, so lines that end on one hold less than they cover.
      last = lines.end
      return lines if text?(last)
      raise(Error, NO_TEXT_AFTER) unless text_after?(last)

      (lines.begin)..(after(last))
    end

    def after(line)
      ((line + 1)..count).find { |each| text?(each) } || count
    end

    def text_after?(line)
      ((line + 1)..count).any? { |each| text?(each) }
    end

    def before(line)
      (line - 1).downto(1).find { |each| text?(each) } || 1
    end

    private def text?(line)
      !@texts[line].to_s.strip.empty?
    end
  end
end
