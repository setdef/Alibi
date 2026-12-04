# frozen_string_literal: true

module Alibi
  class Answer
    TRAILING = /[[:space:]]+\z/
    private_constant(:TRAILING)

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

    private def lines
      text = @bytes.dup.force_encoding(Encoding::UTF_8)
      raise(Error, "the answer in #{@source} isn't UTF-8 text") unless text.valid_encoding?

      text.gsub("\r\n", "\n").lines
    end
  end
end
