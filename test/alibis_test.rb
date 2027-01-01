# frozen_string_literal: true

require "alibi_check"
require "alibi_ids"
require "linear_steps"
require "test_helper"

# An alibi file's alibis, checked against a project in both directions: every match has exactly one alibi, and every
# alibi excuses exactly one match.
class AlibisTest < Minitest::Test
  include AlibiCheck
  include LinearSteps

  BOTH = "lib/a.rb:2: 2 alibis excuse this match: #{AlibiIds.called("def a\nx # TODO")} on lines 1 to 2 and " \
    "#{AlibiIds.called("x # TODO\nend")} on lines 2 to 3; keep one:   x # TODO".freeze
  THREE = "lib/a.rb:2: 3 alibis excuse this match: #{AlibiIds.called("def a\nx # TODO")} on lines 1 to 2, " \
    "#{AlibiIds.called("x # TODO\nend")} on lines 2 to 3, and #{AlibiIds.called('x # TODO')} on line 2; keep one:   " \
    "x # TODO".freeze
  BLANK = "#{AlibiIds.called('x # TODO')} has a blank reason: say why its match is necessary here, for a reader who " \
    "wasn't there".freeze
  SHARED = "#{AlibiIds.called('def b')} in lib/a.rb and #{AlibiIds.called('y # TODO')} in lib/a.rb share a reason, " \
    "whitespace aside: give each its own, since a reason argues for one place".freeze
  private_constant(:BOTH, :THREE, :BLANK, :SHARED)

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

  def test_a_blank_reason_is_an_error
    ["", " ", "\n  \t\n", "\u00A0"].each do |reason|
      error = assert_raises(Alibi::Error) { alibi("x # TODO", reason:) }

      assert_equal(BLANK, error.message)
    end
  end

  def test_a_path_outside_the_project_root_is_an_error
    ["/etc/passwd", "C:/x", "~/x", "lib/../../x", "a\0b"].each do |path|
      assert_raises(Alibi::Error, path) { alibi("x # TODO", path:) }
    end
    error = assert_raises(Alibi::Error) { alibi("x # TODO", path: "../a.rb") }

    assert_equal(
      "#{AlibiIds.called('x # TODO', path: '../a.rb')} has the path \"../a.rb\", which has a \"..\" segment: keep " \
        "it inside the folder where Alibi runs",
      error.message
    )
  end

  def test_two_alibis_with_one_reason_are_an_error
    error = assert_raises(Alibi::Error) { check(alibi("def b", reason: "Why."), alibi("y # TODO", reason: "Why.")) }

    assert_equal(SHARED, error.message)
  end

  def test_reasons_are_compared_with_their_whitespace_collapsed
    first = alibi("def b", reason: "Waits on #12,\n  which ships soon.")
    second = alibi("y # TODO", reason: " Waits on #12, which\tships soon.\n")

    error = assert_raises(Alibi::Error) { check(first, second) }

    assert_equal(SHARED, error.message)
  end

  def test_names_every_alibi_that_shares_a_reason
    alibis = [alibi("def b", reason: "Why."), alibi("y # TODO", reason: "Why."), alibi("def a", reason: "Why.")]
    error = assert_raises(Alibi::Error) { check(*alibis) }

    assert_includes(
      error.message,
      "#{AlibiIds.called('y # TODO')} in lib/a.rb, and #{AlibiIds.called('def a')} in lib/a.rb share"
    )
  end

  def test_alibis_with_different_reasons_are_fine
    assert_predicate(check(*code_alibis), :passed?)
  end

  def test_an_occurrence_counts_from_one
    error = assert_raises(Alibi::Error) { alibi("x # TODO", occurrence: 0) }

    assert_equal(
      "#{AlibiIds.called('x # TODO', occurrence: 0)} has occurrence 0: count the matches in its snippet from 1",
      error.message
    )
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
