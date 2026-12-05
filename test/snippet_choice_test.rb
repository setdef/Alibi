# frozen_string_literal: true

require "test_helper"

# The snippet that alibi add writes for a match: the fewest lines around it that occur once in its file.
class SnippetChoiceTest < Minitest::Test
  def test_is_the_line_of_the_match_alone_when_that_line_occurs_once
    choice = choice("def a\n  x # TODO\nend\n", line: 2)

    assert_equal(["  x # TODO", nil], [choice.snippet.as_copied, choice.occurrence])
  end

  def test_grows_by_the_line_after_the_match_first_when_its_line_occurs_again
    choice = choice("def a\n  x # TODO\nend\ndef b\n  x # TODO\n  y\nend\n", line: 2)

    assert_equal("  x # TODO\nend", choice.snippet.as_copied)
  end

  def test_grows_by_the_line_before_next_when_the_line_after_does_not_make_it_occur_once
    choice = choice("def a\n  x # TODO\nend\ndef b\n  x # TODO\nend\n", line: 5)

    assert_equal("def b\n  x # TODO\nend", choice.snippet.as_copied)
  end

  def test_grows_by_the_line_before_when_the_match_is_on_the_last_line
    choice = choice("a\nx # TODO\nb\nx # TODO", line: 4)

    assert_equal("b\nx # TODO", choice.snippet.as_copied)
  end

  def test_grows_by_the_line_after_again_when_the_match_is_on_the_first_line
    choice = choice("x # TODO\na\nx # TODO\na\nb\n", line: 1)

    assert_equal("x # TODO\na\nx # TODO", choice.snippet.as_copied)
  end

  def test_grows_from_a_match_on_a_blank_line_until_the_snippet_holds_text
    file = Alibi::ProjectFile.new("lib/a.rb", "a\n\nb\n")
    match, = file.matches(/^\n/)

    assert_equal("\nb", Alibi::SnippetChoice.new(file, match, [match]).snippet.as_copied)
  end

  def test_ignores_the_indent_of_each_line_as_the_check_compares_them
    choice = choice("  x # TODO\nx # TODO\nend\n", line: 2)

    assert_equal("x # TODO\nend", choice.snippet.as_copied)
  end

  def test_covers_every_line_of_a_match_that_spans_lines
    file = Alibi::ProjectFile.new("lib/a.rb", "begin\nrescue\nend\n")
    match, = file.matches(/begin\nrescue/)

    assert_equal("begin\nrescue", Alibi::SnippetChoice.new(file, match, [match]).snippet.as_copied)
  end

  def test_counts_to_the_match_among_the_others_on_its_line
    file = Alibi::ProjectFile.new("lib/a.rb", "x # TODO # TODO\n")
    matches = file.matches(/TODO/)
    choice = Alibi::SnippetChoice.new(file, matches.last, matches)

    assert_equal(["x # TODO # TODO", 2], [choice.snippet.as_copied, choice.occurrence])
  end

  def test_counts_to_the_match_among_matches_found_by_another_run_of_the_pattern
    file = Alibi::ProjectFile.new("lib/a.rb", "x # TODO # TODO\n")
    choice = Alibi::SnippetChoice.new(file, file.matches(/TODO/).last, file.matches(/TODO/))

    assert_equal(2, choice.occurrence)
  end

  def test_counts_to_the_match_among_the_others_in_the_lines_it_grew_by
    choice = choice("x # TODO\ny # TODO\nx # TODO\nz\n", line: 3)

    assert_equal(["x # TODO\nz", nil], [choice.snippet.as_copied, choice.occurrence])
    grown = choice("a\ny # TODO\nx # TODO\na\ny # TODO\nx # TODO\na\n", line: 3)

    assert_equal(["y # TODO\nx # TODO\na\ny # TODO", 2], [grown.snippet.as_copied, grown.occurrence])
  end

  def test_takes_the_whole_file_when_no_fewer_lines_occur_once
    choice = choice("x # TODO\nx # TODO\nx # TODO\n", line: 2)

    assert_equal("x # TODO\nx # TODO\nx # TODO", choice.snippet.as_copied)
    assert_equal(2, choice.occurrence)
  end

  def test_grows_past_a_blank_line_that_ends_it_since_a_snippet_ends_with_its_last_line_of_text
    choice = choice("x # TODO\n\nx # TODO\n\ny\n", line: 3)

    assert_equal("x # TODO\n\ny", choice.snippet.as_copied)
  end

  def test_is_a_snippet_that_occurs_once_in_its_file_and_holds_its_match
    file = Alibi::ProjectFile.new("lib/a.rb", "a\nb # TODO\na\nb # TODO\nc\na\nb # TODO\n")
    matches = file.matches(/TODO/)

    matches.each do |match|
      places, excused = excused_by(file, Alibi::SnippetChoice.new(file, match, matches), matches)

      assert_equal(1, places.size, match.address)
      assert_same(match, excused, match.address)
    end
  end

  # Where the choice's snippet occurs in the file, and the match it excuses there, as the check finds them.
  private def excused_by(file, choice, matches)
    places = file.snippet_index.places(choice.snippet)
    held = Alibi::CheckedFile.new({ choice.snippet => places }, matches).matches_within(places.first)
    [places, held[(choice.occurrence || 1) - 1]]
  end

  private def choice(text, line:)
    file = Alibi::ProjectFile.new("lib/a.rb", text)
    matches = file.matches(/TODO/)
    Alibi::SnippetChoice.new(file, matches.find { |match| match.address.start_with?("lib/a.rb:#{line}:") }, matches)
  end
end
