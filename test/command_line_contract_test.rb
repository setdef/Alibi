# frozen_string_literal: true

require "test_helper"
require_relative("command_line_cases")
require_relative("command_line_outcome")
require_relative("usage_spec")

# Checks that Alibi's Request and `usage explain` agree on every command line the spec, alibi.usage.kdl, defines:
# whether it is accepted, which flags it names, and which alibi files it gives.
#
# usage can't say one thing Alibi does, so a test of its own records it: a word with no `.` or `/` before a `--` is an
# error in Alibi (setdef/Alibi#9), and usage gives it to the alibi files like any other word.
class CommandLineContractTest < Minitest::Test
  SPEC = UsageSpec.load
  CASES = CommandLineCases.new(SPEC).all
  USAGE = CommandLineOutcome::Usage.new
  PARSED = CommandLineOutcome::Parsed.new
  private_constant(:SPEC, :CASES, :USAGE, :PARSED)

  def test_alibi_and_usage_agree_on_every_command_line_the_spec_defines
    disagreements = CASES.reject { |argv| USAGE.outcome(argv) == PARSED.outcome(argv) }

    assert_empty(disagreements.map { |argv| "alibi #{argv.join(' ')}: #{USAGE.outcome(argv)} #{PARSED.outcome(argv)}" })
  end

  def test_the_cases_use_every_switch_of_every_flag
    assert_empty(SPEC.switches - CASES.flatten)
  end

  def test_the_cases_give_the_argument_words_and_leave_it_out
    assert_equal(["FILE"], SPEC.arguments, "this test names the one argument the spec has: cover each new one")
    assert_includes(CASES, [])
    assert_includes(CASES, ["a.kdl", "b.kdl"])
  end

  def test_the_cases_include_every_example_of_the_spec
    assert_empty(SPEC.examples - CASES)
  end

  def test_the_cases_have_both_accepted_and_refused_command_lines
    refusals = CASES.map { |argv| USAGE.outcome(argv).refused }

    assert_includes(refusals, true)
    assert_includes(refusals, false)
  end

  # usage gives a word with no `.` or `/` to the alibi files, so a command line with one is accepted there. Alibi
  # raises its own error, and so the cases above leave such words out. It does so for `list` too, unless it is the
  # first word, and for a flag before `list`, which usage reads as the command.
  def test_alibi_refuses_a_word_that_usage_gives_to_the_alibi_files
    [%w[unsafe], %w[a.kdl unsafe], %w[unsafe -- a.kdl], %w[a.kdl list], %w[--help list], %w[list unsafe]].each do |argv|
      assert_equal(CommandLineOutcome::REFUSED, PARSED.outcome(argv), argv.inspect)
      refute_predicate(USAGE.outcome(argv), :refused, argv.inspect)
    end
  end
end
