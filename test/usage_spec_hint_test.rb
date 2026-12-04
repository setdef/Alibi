# frozen_string_literal: true

require "test_helper"

# What UsageSpec says to run after a command line that Alibi can't use.
class UsageSpecHintTest < Minitest::Test
  SPEC = Alibi::UsageSpec.new
  private_constant(:SPEC)

  def test_a_command_line_with_no_command_is_sent_to_the_help_of_alibi
    assert_equal("run alibi --help to see how to use Alibi", SPEC.hint(["--bogus"]))
  end

  def test_a_command_line_with_no_word_is_sent_to_the_help_of_alibi
    assert_equal("run alibi --help to see how to use Alibi", SPEC.hint([]))
  end

  def test_a_command_line_that_starts_with_list_is_sent_to_the_help_of_list
    assert_equal("run alibi list --help to see how to use alibi list", SPEC.hint(["list", "--bogus"]))
  end

  def test_list_after_another_word_is_no_command_so_the_line_is_sent_to_the_help_of_alibi
    assert_equal("run alibi --help to see how to use Alibi", SPEC.hint(["--help", "list"]))
    assert_equal("run alibi --help to see how to use Alibi", SPEC.hint(["--", "list"]))
  end
end
