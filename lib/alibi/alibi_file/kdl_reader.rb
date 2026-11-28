# frozen_string_literal: true

require "kdl"
require "timeout"
require_relative("after_brace_parser")
require_relative("end_of_text")

module Alibi
  class AlibiFile
    class KdlReader
      # The gem makes tokenizers of its own, so the check has to be in the class: see EndOfText.
      KDL::Tokenizer.prepend(EndOfText)

      LIMIT = 5
      private_constant(:LIMIT)

      def initialize(source, limit: LIMIT, parser: AfterBraceParser.new(parse_types: false))
        @text = source.dup.force_encoding(Encoding::UTF_8)
        @limit = limit
        @parser = parser
        freeze
      end

      def nodes
        raise(Error, "the alibi file isn't UTF-8 text") unless @text.valid_encoding?

        parse.nodes
      rescue KDL::Error, Timeout::Error, TypeError => e
        raise(Error, said(e))
      end

      private def parse
        # The parse reads a string in memory and holds no lock, file, or other resource, so the limit can stop it
        # wherever it is. It is a backstop for a fault of the kdl gem that nobody has found yet. Timeout stops the
        # thread with an exception that is not a StandardError, so the gem's `rescue => e` doesn't catch it.
        Timeout.timeout(@limit) { @parser.parse(@text) }
      end

      private def said(error)
        case error
        when KDL::Error then error.message
        when Timeout::Error then "reading the alibi file as KDL took longer than #{@limit} seconds, so Alibi gave up"
        else "the text ends in the middle of a string (#{end_line}:#{end_column})"
        end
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
