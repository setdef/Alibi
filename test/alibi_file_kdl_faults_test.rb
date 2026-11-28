# frozen_string_literal: true

require "test_helper"
require "timeout"

# Alibi's reading of an alibi file where the kdl gem, 2.2.0, gets KDL 2 wrong: a block comment that never ends makes the
# gem loop forever, a string that a backslash ends makes it raise a TypeError, and a space or a comment after a
# closing brace is refused. These tests fail when a workaround breaks, and when a release of the gem fixes a fault they
# say which workaround to drop.
class AlibiFileKdlFaultsTest < Minitest::Test
  HEAD = %(files "a"\npattern "x"\n)
  private_constant(:HEAD)

  # The timeout turns a reader that hangs into a failing test, and the texts are the ways a comment can be left open: at
  # the start, after a node, nested, and after the `\` that continues a line, which the gem reads with a tokenizer of
  # its own.
  def test_a_block_comment_with_no_end_is_an_error_where_the_gem_would_read_forever
    [
      ["/*", 1],
      [%(files "a" /* b\n), 2],
      [%(files "a"\n/* b /* c */\n\n), 4],
      [%(files "a" \\\n  /* b), 2],
    ].each { |text, line| assert_ends_inside_a_comment(text, line) }
  end

  def test_a_block_comment_with_an_end_is_read
    alibi_file = Alibi::AlibiFile.parse(%(/* a /* b */ c */ files "a" /* d */\npattern "x" /* e */))

    assert_instance_of(Alibi::AlibiFile, alibi_file)
  end

  def test_a_string_that_a_backslash_ends_the_text_in_is_an_error_at_the_end_of_the_text
    error = assert_raises(Alibi::Error) { Alibi::AlibiFile.parse(%(files "a"\npattern "b\\)) }

    assert_equal("the text ends in the middle of a string (2:12)", error.message)
  end

  def test_a_space_or_a_comment_after_a_closing_brace_is_read
    ["} \n", "}\t\n", "} // done\n", "} /* done */\n", "}  \r\n", "} "].each do |ending|
      alibi_file = Alibi::AlibiFile.parse(%(#{HEAD}alibi "a" {\n  snippet "s"\n  reason "r"\n#{ending}))

      assert_instance_of(Alibi::AlibiFile, alibi_file, ending)
    end
  end

  def test_a_word_after_a_closing_brace_is_still_an_error
    error = assert_raises(Alibi::Error) do
      Alibi::AlibiFile.parse(%(#{HEAD}alibi "a" {\n  snippet "s"\n  reason "r"\n} x\n))
    end

    assert_match(/\(6:\d+\)\z/, error.message)
  end

  private def assert_ends_inside_a_comment(text, line)
    error = Timeout.timeout(5) { assert_raises(Alibi::Error, text) { Alibi::AlibiFile.parse(text) } }

    assert_equal(
      "the text ends inside a block comment, which has no `*/` (the text ends on line #{line})",
      error.message,
      text
    )
  end
end
