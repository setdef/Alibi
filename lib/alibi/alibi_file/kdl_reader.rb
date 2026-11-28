# frozen_string_literal: true

require "kdl"
require_relative("after_brace_parser")
require_relative("end_of_text")

module Alibi
  class AlibiFile
    class KdlReader
      # The gem makes tokenizers of its own, so the check has to be in the class: see EndOfText.
      KDL::Tokenizer.prepend(EndOfText)

      def initialize(source)
        @text = source.dup.force_encoding(Encoding::UTF_8)
        @parser = AfterBraceParser.new(parse_types: false)
        freeze
      end

      def nodes
        raise(Error, "the alibi file isn't UTF-8 text") unless @text.valid_encoding?

        @parser.parse(@text).nodes
      rescue KDL::Error => e
        raise(Error, e.message)
      rescue TypeError
        raise(Error, "the text ends in the middle of a string (#{end_line}:#{end_column})")
      end

      private def end_line
        @text.lines.size
      end

      private def end_column
        @text.lines.last.to_s.length + 1
      end
    end
  end
end
