# frozen_string_literal: true

# SPDX-SnippetBegin
# SPDX-License-Identifier: MIT
# SPDX-SnippetCopyrightText: 2026 setdef <kerrick@setdef.com>
# SPDX-SnippetComment: setdef/Proof lib/proof/kdl_lines/end_of_text.rb; changed the namespace and the message
require "kdl"

module Alibi
  class AlibiFile
    module EndOfText
      REACH = 8
      ENDS_IN_COMMENT = "the text ends inside a block comment, which has no `*/` (the text ends on line %d)"
      private_constant(:REACH, :ENDS_IN_COMMENT)

      def [](index)
        # In a block comment with no end, the gem's tokenizer reads nothing and moves on, forever. It makes more than
        # one tokenizer in a parse, and the tokenizer for a continued line is made inside the gem, so the check is
        # in the class and not in a parser's own tokenizer.
        # The gem's tokenizer looks at most four characters ahead, so a read past the text by more than REACH is a
        # tokenizer that has run off the end.
        # Proof's error carries the tokenizer's column, which is past the text by then, so this one names the line the
        # text ends on.
        raise_error(KDL::ParseError.new(format(ENDS_IN_COMMENT, @line), @filename)) if index > @str.length + REACH
        super
      end
    end
  end
end
# SPDX-SnippetEnd
