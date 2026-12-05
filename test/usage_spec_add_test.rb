# frozen_string_literal: true

require "test_helper"

# How the usage spec reads the command `add`: its alibi file, and its match address, which is no alibi file.
class UsageSpecAddTest < Minitest::Test
  SPEC = Alibi::UsageSpec.new
  private_constant(:SPEC)

  def test_add_as_the_first_argument_is_the_command_with_its_alibi_file_and_its_match_address
    parsed = SPEC.read(%w[add a.kdl lib/a.rb:2 --tried-file t.txt])

    assert_predicate(parsed, :add?)
    assert_equal(
      [["a.kdl"], ["lib/a.rb:2"], ["t.txt"]],
      [parsed.alibi_files, parsed.values("match"), parsed.values("tried-file")]
    )
  end

  def test_a_match_address_with_no_dot_and_no_slash_is_no_word_that_a_request_refuses
    parsed = SPEC.read(%w[add a.kdl Makefile:3])

    assert_equal([[], ["Makefile:3"]], [parsed.unseparated_files - ["a.kdl"], parsed.values("match")])
    assert_equal("a.kdl", Alibi::Request.new(parsed).add.alibi_file)
  end

  def test_the_alibi_file_and_the_match_address_may_follow_the_separator
    parsed = SPEC.read(%w[add -- unsafe lib/a.rb:2])

    assert_equal([["unsafe"], ["lib/a.rb:2"]], [parsed.alibi_files, parsed.values("match")])
  end

  def test_a_third_word_is_a_fault
    error = assert_raises(Alibi::UsageError) { SPEC.read(%w[add a.kdl lib/a.rb:2 lib/a.rb:3]) }

    assert_equal(["unexpected word: lib/a.rb:3"], error.faults)
  end

  def test_a_flag_that_takes_a_value_is_a_fault_when_it_is_given_twice_and_names_the_flag
    %w[--tried-file --evidence-file --unfixable-file --reason-file].each do |flag|
      error = assert_raises(Alibi::UsageError) { SPEC.read(["add", "a.kdl", "lib/a.rb:2", flag, "x", flag, "y"]) }

      assert_equal(["#{flag} was given 2 times: give it once"], error.faults)
    end
  end

  def test_the_help_flag_beside_a_flag_given_twice_is_the_help_of_the_command_and_no_fault
    parsed = SPEC.read(%w[add --help --tried-file a --tried-file b])

    assert_predicate(parsed, :add?)
    assert(parsed.flag?("help"))
  end

  def test_the_hint_for_a_command_line_that_starts_with_add_is_the_help_of_add
    assert_equal("run alibi add --help to see how to use alibi add", SPEC.hint(%w[add a.kdl --bogus]))
  end
end
