# frozen_string_literal: true

require "test_helper"

class WalkSummaryTest < Minitest::Test
  MATCH = Alibi::Match.new(path: "lib/a.rb", line: 2, text: "x # TODO", column: 5)
  private_constant(:MATCH)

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

  def test_a_summary_of_no_steps_is_where_a_walk_starts
    assert_equal("wrote no alibi; to check it, run alibi todo.kdl", Alibi::WalkSummary.new("todo.kdl").to_s)
  end

  def test_goes_through_each_match_with_how_many_are_left_and_adds_a_step_for_what_the_block_answers
    matches = Alibi::UnexcusedMatches.new([MATCH, MATCH])
    seen = []
    summary = Alibi::WalkSummary.new("todo.kdl").through(matches) do |match, left|
      seen.push([match.address, left])
      seen.size == 1
    end

    assert_equal([["lib/a.rb:2:5", 2], ["lib/a.rb:2:5", 1]], seen)
    assert_equal("wrote 1 alibi and left 1 match for a fix of the code; to check it, run alibi todo.kdl", summary.to_s)
  end

  def test_goes_through_a_match_as_one_more_step_for_what_the_block_answers
    wrote = Alibi::WalkSummary.new("todo.kdl").step(MATCH) { true }
      .step(MATCH) { false }

    assert_equal("wrote 1 alibi and left 1 match for a fix of the code; to check it, run alibi todo.kdl", wrote.to_s)
  end

  def test_going_through_a_match_leaves_the_summary_it_started_from_as_it_was
    summary = Alibi::WalkSummary.new("todo.kdl")
    summary.step(MATCH) { true }

    assert_equal("wrote no alibi; to check it, run alibi todo.kdl", summary.to_s)
  end

  def test_an_editor_that_failed_at_a_match_says_nothing_was_written_for_it_and_that_the_alibis_before_it_stay
    summary = Alibi::WalkSummary.new("todo.kdl", [true, false, true])
    error = assert_raises(Alibi::Stopped) { summary.step(MATCH) { raise(Alibi::EditorStopped.new("vim", 1)) } }

    assert_equal(
      [
"nothing was written for lib/a.rb:2:5, since the editor `vim` ended with status 1; " \
  "todo.kdl keeps the 2 alibis that this walk added before it",
],
      error.faults
    )
  end

  def test_an_editor_that_failed_after_one_alibi_keeps_one_alibi
    summary = Alibi::WalkSummary.new("todo.kdl", [true])
    error = assert_raises(Alibi::Stopped) { summary.step(MATCH) { raise(Alibi::EditorStopped.new("vim", 1)) } }

    assert_includes(error.message, "todo.kdl keeps the 1 alibi that this walk added before it")
  end

  def test_an_editor_that_failed_before_any_alibi_says_the_walk_had_added_none
    error = assert_raises(Alibi::Stopped) do
      Alibi::WalkSummary.new("todo.kdl", [false]).step(MATCH) { raise(Alibi::EditorStopped.new("vim", 1)) }
    end

    assert_operator(error.message, :end_with?, "; this walk had added no alibi before it")
  end

  def test_any_other_error_of_a_step_ends_the_walk_as_it_is
    error = assert_raises(Alibi::Error) do
      Alibi::WalkSummary.new("todo.kdl").step(MATCH) { raise(Alibi::Error, "no editor") }
    end

    assert_equal("no editor", error.message)
  end
end
