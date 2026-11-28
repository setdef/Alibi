# frozen_string_literal: true

require "alibi_check"
require "linear_steps"
require "test_helper"

# An alibi file's alibis, checked against a project in both directions: every match has exactly one alibi, and every
# alibi excuses exactly one match.
class AlibisTest < Minitest::Test
  include AlibiCheck
  include LinearSteps

  BOTH = 'lib/a.rb:2: 2 alibis excuse this match: the alibi for "def a" on lines 1 to 2 and the alibi for ' \
    '"x # TODO" on lines 2 to 3; keep one:   x # TODO'
  THREE = 'lib/a.rb:2: 3 alibis excuse this match: the alibi for "def a" on lines 1 to 2, the alibi for ' \
    '"x # TODO" on lines 2 to 3, and the alibi for "x # TODO" on line 2; keep one:   x # TODO'
  private_constant(:BOTH, :THREE)

  def test_passes_when_each_match_has_exactly_one_alibi
    verdict = check(*code_alibis)

    assert_predicate(verdict, :passed?)
    assert_empty(verdict.to_a)
    assert_equal(4, verdict.matches_found)
  end

  def test_compares_each_line_without_its_leading_whitespace
    assert_predicate(check(alibi("def a\n    x # TODO"), file: "  def a\nx # TODO\n"), :passed?)
  end

  def test_a_match_no_alibi_excuses_fails_as_it_does_without_alibis
    verdict = check(alibi("x # TODO\nend"), file: "x # TODO\nend\n\nx # TODO\n")

    assert_equal(["lib/a.rb:4: x # TODO"], verdict.map(&:to_s))
    assert_equal([1, 0], [verdict.matches_failed, verdict.alibis_failed])
  end

  def test_two_alibis_that_excuse_one_match_fail_on_that_match
    verdict = check(alibi("def a\nx # TODO"), *code_alibis)

    assert_equal([BOTH], verdict.map(&:to_s))
    assert_equal([1, 0], [verdict.matches_failed, verdict.alibis_failed])
  end

  def test_names_every_alibi_that_excuses_a_match_when_there_are_more_than_two
    alibis = [alibi("def a\nx # TODO"), alibi("x # TODO\nend"), alibi("x # TODO")]
    verdict = check(*alibis, file: "def a\n  x # TODO\nend\n")

    assert_equal([THREE], verdict.map(&:to_s))
  end

  def test_an_occurrence_counts_from_one
    error = assert_raises(Alibi::Error) { alibi("x # TODO", occurrence: 0) }

    assert_equal("the alibi for \"x # TODO\" has occurrence 0: count the matches in its snippet from 1", error.message)
  end

  def test_pairs_each_alibi_with_its_match_in_steps_that_grow_with_the_alibis_and_matches
    verdict = assert_linear_steps(1000) do |size|
      file = (0...size).sum("") { "x = #{it} # TODO\n" }
      alibis = Array.new(size) { alibi("x = #{it} # TODO") }
      -> { check(*alibis, file:) }
    end

    assert_predicate(verdict, :passed?)
  end
end
