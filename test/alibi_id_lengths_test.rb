# frozen_string_literal: true

require "alibi_check"
require "alibi_ids"
require "test_helper"

# How many digits of its ID a message shows for an alibi: seven, or as many as tell it apart from the other alibis in its
# alibi file.
class AlibiIdLengthsTest < Minitest::Test
  include AlibiCheck

  # Snippets found by searching "x0", "x1", and so on, for the path lib/a.rb and no occurrence. The IDs of the first two
  # share seven digits, and the IDs of the last two share eight.
  SEVEN = %w[x46196 x61974].freeze
  EIGHT = %w[x11522 x71225].freeze
  private_constant(:SEVEN, :EIGHT)

  def test_the_alibis_found_by_the_search_share_the_digits_the_tests_rely_on
    assert_equal([1, 2, 1, 2], [distinct(SEVEN, 7), distinct(SEVEN, 8), distinct(EIGHT, 8), distinct(EIGHT, 9)])
  end

  def test_two_alibis_that_share_seven_digits_are_each_shown_with_eight
    assert_equal(lines(SEVEN, 8), stale(SEVEN))
  end

  def test_two_alibis_that_share_eight_digits_are_each_shown_with_nine
    assert_equal(lines(EIGHT, 9), stale(EIGHT))
  end

  def test_an_alibi_that_shares_no_digits_with_the_others_stays_at_seven
    assert_equal([*lines(SEVEN, 8), *lines(["z # TODO"], 7)], stale([*SEVEN, "z # TODO"]))
  end

  def test_each_alibi_is_shown_with_the_digits_that_tell_it_apart_from_the_alibis_that_share_its_first_digits
    assert_equal([*lines(SEVEN, 8), *lines(EIGHT.take(1), 7)], stale([*SEVEN, EIGHT.first]))
  end

  def test_an_alibi_with_no_other_in_its_file_is_shown_with_seven
    assert_equal(lines(SEVEN.take(1), 7), stale(SEVEN.take(1)))
  end

  def test_two_alibis_for_one_place_have_one_id_that_stays_at_seven
    verdict = check(alibi("x # TODO\nend"), alibi("x # TODO\nend"), file: "x # TODO\nend\n")
    called = AlibiIds.called("x # TODO\nend")
    both = "#{called} on lines 1 to 2 and #{called} on lines 1 to 2"

    assert_equal(["lib/a.rb:1: 2 alibis excuse this match: #{both}; keep one: x # TODO"], verdict.map(&:to_s))
  end

  def test_two_alibis_that_share_a_reason_are_each_named_with_the_digits_that_tell_it_apart
    error = assert_raises(Alibi::Error) { check(*SEVEN.map { alibi(it, reason: "Why.") }) }
    first, last = SEVEN.map { "#{AlibiIds.called(it, length: 8)} in lib/a.rb" }

    assert_includes(error.message, "#{first} and #{last}")
  end

  private def distinct(snippets, length)
    shown = snippets.to_set { AlibiIds.id(it, length:) }
    shown.size
  end

  private def stale(snippets)
    check(*snippets.map { alibi(it) }, file: "").map(&:to_s)
  end

  private def lines(snippets, length)
    snippets.map { "lib/a.rb: #{AlibiIds.called(it, length:)} #{STALE}" }
  end
end
