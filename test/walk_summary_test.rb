# frozen_string_literal: true

require "test_helper"

class WalkSummaryTest < Minitest::Test
  def test_says_how_many_alibis_it_wrote_and_the_command_that_checks_them
    summary = Alibi::WalkSummary.new("todo.kdl", [true, true, true])

    assert_equal("wrote 3 alibis; to check it, run alibi todo.kdl", summary.to_s)
  end

  def test_says_how_many_matches_it_left_for_a_fix_of_the_code
    summary = Alibi::WalkSummary.new("todo.kdl", [true, false, true])

    assert_equal(
      "wrote 2 alibis and left 1 match for a fix of the code; to check it, run alibi todo.kdl",
      summary.to_s
    )
  end

  def test_says_it_wrote_no_alibi_when_it_wrote_none
    summary = Alibi::WalkSummary.new("todo.kdl", [false, false, false])

    assert_equal(
      "wrote no alibi and left 3 matches for a fix of the code; to check it, run alibi todo.kdl",
      summary.to_s
    )
  end

  def test_counts_one_alibi_as_one_and_writes_the_alibi_file_as_a_file_word
    summary = Alibi::WalkSummary.new("unsafe", [true])

    assert_equal("wrote 1 alibi; to check it, run alibi #{Alibi::FileWord.new('unsafe')}", summary.to_s)
  end
end
