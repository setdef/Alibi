# frozen_string_literal: true

require "sealed_text"
require "test_helper"

# What Alibi's reading of an alibi file says in each place where the kdl gem, 2.2.0, got KDL 2 wrong or failed: a block
# comment that never ends, a string that a backslash ends the text in, and a space or a comment after a closing brace.
# Alibi reads with ferro-kdl 0.3.0. Each message is ferro-kdl's, so a release of ferro-kdl that words one
# differently or reads one of these texts differently fails its test, which says what changed.
class AlibiFileKdlFaultsTest < Minitest::Test
  include(SealedText)

  HEAD = %(files "a"\npattern "x"\n)
  private_constant(:HEAD)

  # The texts are the ways a comment can be left open: at the start, after a node, nested, and after the `\` that
  # continues a line. ferro-kdl ends each with an error at once. Where it reports the comment itself, it spans the
  # whole text, so the place is the start of the file; otherwise it reports the string before the comment.
  def test_a_block_comment_with_no_end_is_an_error_at_once
    [
      ["/*", "Expected closing of multi-line comment (1:1)"],
      [%(files "a" /* b\n), "Expected quoted string (1:7)"],
      [%(files "a"\n/* b /* c */\n\n), "Expected closing of multi-line comment (1:1)"],
      [%(files "a" \\\n  /* b), "Expected quoted string (1:7)"],
    ].each do |text, message|
      error = assert_raises(Alibi::Error, text) { Alibi::AlibiFile.parse(text) }

      assert_equal(message, error.message, text)
    end
  end

  # ferro-kdl spans the text from its start to the property, so the place is `(1:1)` wherever the property is.
  def test_a_property_with_no_value_is_an_error_at_the_start_of_the_text_wherever_it_is
    error = assert_raises(Alibi::Error) { Alibi::AlibiFile.parse(%(files "a"\npattern "x" y=\n)) }

    assert_equal("Expected property value (1:1)", error.message)
  end

  def test_a_block_comment_with_an_end_is_read
    alibi_file = Alibi::AlibiFile.parse(sealed_nodes(%(/* a /* b */ c */ files "a" /* d */\npattern "x" /* e */)))

    assert_instance_of(Alibi::AlibiFile, alibi_file)
  end

  def test_a_string_that_a_backslash_ends_the_text_in_is_an_error_where_the_string_starts
    error = assert_raises(Alibi::Error) { Alibi::AlibiFile.parse(%(files "a"\npattern "b\\)) }

    assert_equal("Expected quoted string (2:9)", error.message)
  end

  def test_a_space_or_a_comment_after_a_closing_brace_is_read
    ["} \n", "}\t\n", "} // done\n", "} /* done */\n", "}  \r\n", "} ", "}  // c\n"].each do |ending|
      assert_instance_of(Alibi::AlibiFile, Alibi::AlibiFile.parse(sealed_nodes(alibi_node(ending))), ending)
    end
  end

  def test_a_closing_brace_that_ends_its_line_is_read
    assert_instance_of(Alibi::AlibiFile, Alibi::AlibiFile.parse(sealed_nodes(alibi_node("}\n"))))
  end

  private def alibi_node(ending)
    %(#{HEAD}alibi "a" {\n  id "261afe4"\n  snippet "s"\n  tried "t"\n  evidence "e"\n  unfixable "u"\n) +
      %(  reason "r"\n#{ending})
  end
end
