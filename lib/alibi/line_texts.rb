# frozen_string_literal: true

module Alibi
  class LineTexts
    NO_TEXT_AFTER = "no alibi can excuse the match that ends on a blank line with no line of text after it: a " \
      "snippet ends on a line of text, so fix the code so that the match no longer ends there"
    private_constant(:NO_TEXT_AFTER)

    def initialize(texts)
      # Puts line 1 at index 1.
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
