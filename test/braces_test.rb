# frozen_string_literal: true

require "test_helper"

class BracesTest < Minitest::Test
  def test_a_glob_with_no_braces_is_one_glob
    assert_equal(1, expansions("lib/**/*.rb"))
    assert_nil(refusal("lib/**/*.rb"))
  end

  def test_each_alternative_of_a_group_is_a_glob
    assert_equal(2, expansions("{a,b}"))
    assert_equal(3, expansions("x.{rb,rake,ru}"))
  end

  def test_groups_one_after_another_multiply
    assert_equal(6, expansions("{a,b}/{c,d,e}"))
  end

  def test_a_group_inside_an_alternative_adds_its_own_alternatives_to_it
    assert_equal(3, expansions("{a,{b,c}}"))
    assert_equal(8, expansions("x{a,b}y{c,{d,e},f}"))
  end

  def test_a_backslash_escapes_the_character_after_it
    assert_equal(1, expansions("\\{a,b\\}"))
    assert_equal(2, expansions("\\\\{a,b}"))
    assert_equal(1, expansions("a\\\n{b"))
  end

  def test_a_comma_or_a_closing_brace_outside_a_group_is_text
    assert_equal(1, expansions("a,b}"))
  end

  def test_a_group_that_is_never_closed_is_text
    assert_equal(1, expansions("{a,b"))
  end

  def test_refuses_braces_that_stand_for_more_globs_than_it_tries
    assert_equal(
      "has braces that stand for 512 globs, which Alibi tries against every path one by one: write braces that " \
        "stand for at most 256",
      refusal("{a,b}" * 9)
    )
  end

  def test_allows_braces_that_stand_for_as_many_globs_as_it_tries
    assert_nil(refusal("{a,b}" * 8))
  end

  # These braces made File.fnmatch? take over a second for each path.
  def test_refuses_braces_that_took_seconds_for_each_path
    refute_nil(refusal("{a,b}" * 22))
  end

  private def expansions(text)
    Alibi::Braces.new(text).expansions
  end

  private def refusal(text)
    Alibi::Braces.new(text).refusal
  end
end
