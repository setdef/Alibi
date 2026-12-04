# frozen_string_literal: true

require "ferro/kdl"

module Alibi
  class AlibiFile
    class KdlReader
      def initialize(source, document: Ferro::Kdl::KdlDocument)
        @text = source.dup.force_encoding(Encoding::UTF_8)
        @document = document
        freeze
      end

      def nodes
        parse.nodes
      rescue Ferro::Kdl::KdlError => e
        raise(Error, Diagnostic.new(e).to_s)
      rescue Ferro::Kdl::Error => e
        raise(Error, "ferro-kdl failed to read the alibi file: #{e.message}")
      end

      private def parse
        raise(Error, "the alibi file isn't UTF-8 text") unless @text.valid_encoding?

        @document.parse(@text)
      end
    end
  end
end
