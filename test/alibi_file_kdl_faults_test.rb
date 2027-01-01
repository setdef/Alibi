# frozen_string_literal: true

require "sealed_text"
require "test_helper"

module Alibi
  class AlibiFileKdlFaultsTest < Minitest::Test
    include(SealedText)

    HEAD = %(files "a"\npattern "x"\n)
    private_constant(:HEAD)

    def test_a_block_comment_with_no_end_is_an_error_at_once
      [
        # ferro-kdl reports an open comment at the start of the text, or as a fault in the string before it.
        ["/*", "Expected closing of multi-line comment (1:1)"],
        [%(files "a" /* b\n), "Expected quoted string (1:7)"],
        [%(files "a"\n/* b /* c */\n\n), "Expected closing of multi-line comment (1:1)"],
        [%(files "a" \\\n  /* b), "Expected quoted string (1:7)"],
      ].each do |text, message|
        error = assert_raises(Error, text) { AlibiFile.parse(text) }

        assert_equal(message, error.message, text)
      end
    end

    def test_a_property_with_no_value_is_an_error_at_the_start_of_the_text_wherever_it_is
      error = assert_raises(Error) { AlibiFile.parse(%(files "a"\npattern "x" y=\n)) }

      assert_equal("Expected property value (1:1)", error.message)
    end

    def test_a_block_comment_with_an_end_is_read
      alibi_file = AlibiFile.parse(sealed_nodes(%(/* a /* b */ c */ files "a" /* d */\npattern "x" /* e */)))

      assert_instance_of(AlibiFile, alibi_file)
    end

    def test_a_string_that_a_backslash_ends_the_text_in_is_an_error_where_the_string_starts
      error = assert_raises(Error) { AlibiFile.parse(%(files "a"\npattern "b\\)) }

      assert_equal("Expected quoted string (2:9)", error.message)
    end

    def test_a_space_or_a_comment_after_a_closing_brace_is_read
      ["} \n", "}\t\n", "} // done\n", "} /* done */\n", "}  \r\n", "} ", "}  // c\n"].each do |ending|
        assert_instance_of(AlibiFile, AlibiFile.parse(sealed_nodes(alibi_node(ending))), ending)
      end
    end

    def test_a_closing_brace_that_ends_its_line_is_read
      assert_instance_of(AlibiFile, AlibiFile.parse(sealed_nodes(alibi_node("}\n"))))
    end

    private def alibi_node(ending)
      %(#{HEAD}alibi "a" {\n  id "261afe4"\n  snippet "s"\n  tried "t"\n  evidence "e"\n  unfixable "u"\n) +
        %(  reason "r"\n#{ending})
    end
  end
end
