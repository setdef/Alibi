# frozen_string_literal: true

require "test_helper"

class SeriesTest < Minitest::Test
  def test_one_item_is_itself
    assert_equal("a", Alibi::Series.new(["a"]).to_s)
  end

  def test_two_items_are_joined_by_and
    assert_equal("a and b", Alibi::Series.new(%w[a b]).to_s)
  end

  def test_more_items_are_separated_by_commas_with_one_before_and
    assert_equal("a, b, and c", Alibi::Series.new(%w[a b c]).to_s)
  end

  def test_two_items_are_joined_by_the_conjunction_it_is_given
    assert_equal("a or b", Alibi::Series.new(%w[a b], conjunction: "or").to_s)
  end

  def test_more_items_have_the_conjunction_it_is_given_after_the_serial_comma
    assert_equal("a, b, or c", Alibi::Series.new(%w[a b c], conjunction: "or").to_s)
  end

  def test_shows_each_item_as_its_text
    assert_equal("1 and b", Alibi::Series.new([1, :b]).to_s)
  end
end
