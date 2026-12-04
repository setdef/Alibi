# frozen_string_literal: true

require "test_helper"

# What Alibi's reading of an alibi file says where the kdl gem, 2.2.0, gets KDL 2 wrong. Alibi calls only the gem's
# public `KDL.parse`, so each of these is the gem's fault, which Alibi wraps from outside: a block comment that never
# ends makes the gem loop forever, and the time limit ends it; a string that a backslash ends makes the gem raise a
# TypeError, and the rescue turns it into a one-line error; and a space or a comment after a closing brace is refused
# with the gem's message. When a release of the gem fixes a fault, the test for it fails and says what changed.
class AlibiFileKdlFaultsTest < Minitest::Test
  HEAD = %(files "a"\npattern "x"\n)
  private_constant(:HEAD)

  # The texts are the ways a comment can be left open: at the start, after a node, nested, and after the `\` that
  # continues a line.
  def test_a_block_comment_with_no_end_is_an_error_that_the_time_limit_ends
    ["/*", %(files "a" /* b\n), %(files "a"\n/* b /* c */\n\n), %(files "a" \\\n  /* b)].each do |text|
      error = assert_raises(Alibi::Error, text) { Alibi::AlibiFile::KdlReader.new(text, limit: 0.05).nodes }

      assert_equal("reading the alibi file as KDL took longer than 0.05 seconds, so Alibi gave up", error.message, text)
    end
  end

  def test_a_block_comment_with_an_end_is_read
    alibi_file = Alibi::AlibiFile.parse(%(/* a /* b */ c */ files "a" /* d */\npattern "x" /* e */))

    assert_instance_of(Alibi::AlibiFile, alibi_file)
  end

  def test_a_string_that_a_backslash_ends_the_text_in_is_an_error_at_the_end_of_the_text
    error = assert_raises(Alibi::Error) { Alibi::AlibiFile.parse(%(files "a"\npattern "b\\)) }

    assert_equal("the text ends in the middle of a string (2:12)", error.message)
  end

  def test_a_space_or_a_comment_after_a_closing_brace_is_refused_with_the_gems_message
    ["} \n", "}\t\n", "} // done\n", "} /* done */\n", "}  \r\n", "} "].each do |ending|
      error = assert_raises(Alibi::Error, ending) { Alibi::AlibiFile.parse(alibi_node(ending)) }

      assert_match(/\Aunexpected .*\(\d+:\d+\)\z/, error.message, ending)
    end
  end

  def test_a_closing_brace_that_ends_its_line_is_read
    assert_instance_of(Alibi::AlibiFile, Alibi::AlibiFile.parse(alibi_node("}\n")))
  end

  private def alibi_node(ending)
    %(#{HEAD}alibi "a" {\n  snippet "s"\n  reason "r"\n#{ending})
  end
end
