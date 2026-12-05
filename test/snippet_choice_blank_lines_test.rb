# frozen_string_literal: true

require "test_helper"

# How the snippet that alibi add writes grows past blank lines: a blank line tells one place from another no better than
# the lines around it, and a snippet ends on a line of text.
class SnippetChoiceBlankLinesTest < Minitest::Test
  def test_grows_from_a_match_on_a_blank_line_until_the_snippet_holds_text
    file = Alibi::ProjectFile.new("lib/a.rb", "a\n\nb\n")
    match, = file.matches(/^\n/)

    assert_equal("\nb", Alibi::SnippetChoice.new(file, match, [match]).snippet.as_copied)
  end

  def test_grows_past_a_blank_line_that_ends_it_since_a_snippet_ends_with_its_last_line_of_text
    choice = choice("x # TODO\n\nx # TODO\n\ny\n", line: 3)

    assert_equal("x # TODO\n\ny", choice.snippet.as_copied)
  end

  def test_grows_after_a_match_that_ends_on_a_blank_line_since_a_snippet_cannot_end_on_one
    file = Alibi::ProjectFile.new("lib/a.rb", "a # TODO\n\n\nb\n")
    match, = file.matches(/TODO\n\n/)

    assert_equal("a # TODO\n\n\nb", Alibi::SnippetChoice.new(file, match, [match]).snippet.as_copied)
  end

  def test_grows_before_a_snippet_that_would_end_on_blank_lines_where_no_text_follows
    file = Alibi::ProjectFile.new("lib/a.rb", "x # TODO\nx # TODO\n\n\n")
    first, last = file.matches(/TODO/)

    assert_equal("x # TODO\nx # TODO", Alibi::SnippetChoice.new(file, last, [first, last]).snippet.as_copied)
  end

  def test_refuses_a_match_that_ends_on_a_blank_line_that_no_line_of_text_follows
    file = Alibi::ProjectFile.new("lib/a.rb", "a # TODO\n\n")
    match, = file.matches(/TODO\n\n/)
    error = assert_raises(Alibi::Error) { Alibi::SnippetChoice.new(file, match, [match]) }

    assert_equal(
      "no alibi can excuse the match that ends on a blank line with no line of text after it: a snippet ends " \
        "on a line of text, so fix the code so that the match no longer ends there",
      error.message
    )
  end

  def test_takes_in_every_blank_line_before_the_first_line_of_text_when_it_grows_before
    choice = choice("\n\nx # TODO\nx # TODO\nx # TODO\n", line: 3)

    assert_equal("\n\nx # TODO\nx # TODO", choice.snippet.as_copied)
  end

  private def choice(text, line:)
    file = Alibi::ProjectFile.new("lib/a.rb", text)
    matches = file.matches(/TODO/)
    Alibi::SnippetChoice.new(file, matches.find { |match| match.address.start_with?("lib/a.rb:#{line}:") }, matches)
  end
end
