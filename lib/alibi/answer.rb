# frozen_string_literal: true

module Alibi
  class Answer
    TRAILING = /[[:space:]]+\z/
    BYTE_ORDER_MARK = "\uFEFF"
    private_constant(:TRAILING, :BYTE_ORDER_MARK)

    def initialize(bytes, source:)
      @bytes = bytes
      @source = source
      freeze
    end

    def to_s
      lines.join.sub(TRAILING, "")
    end

    def empty?
      to_s.empty?
    end

    def without_comments(marker)
      kept = lines.reject { |line| line.start_with?(marker) }
      Answer.new(kept.join, source: @source)
    end

    def marked_with?(marker)
      lines.any? { |line| line.start_with?(marker) }
    end

    private def lines
      text = @bytes.dup.force_encoding(Encoding::UTF_8)
      raise(Error, "the answer in #{@source} isn't UTF-8 text") unless text.valid_encoding?

      # Some Windows editors start a file with the mark, where its author can't see it.
      text.delete_prefix(BYTE_ORDER_MARK).gsub("\r\n", "\n").lines
    end
  end
end
