# frozen_string_literal: true

require "kdl"

module Alibi
  class AlibiFile
    class KdlReader
      def initialize(source)
        @text = source.dup.force_encoding(Encoding::UTF_8)
        freeze
      end

      def nodes
        raise(Error, "the alibi file isn't UTF-8 text") unless @text.valid_encoding?

        # Without a version, the kdl gem reads a document it can't parse as
        # KDL 2 as KDL 1. Without parse_types: false, it turns an annotated
        # value into an object of the annotation's type.
        KDL.parse(@text, version: 2, parse_types: false).nodes
      rescue KDL::Error => e
        raise(Error, e.message)
      end
    end
  end
end
