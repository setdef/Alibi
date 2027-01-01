# frozen_string_literal: true

require "test_helper"

module Alibi
  class SnippetTest < Minitest::Test
    FILE = <<~RUBY
      def a
        x = 1 # TODO
      end

      def b
        x = 1 # TODO
        y = 2
      end
    RUBY
    # RollingHash gives both runs one hash. SnippetIndex numbers a line by where it first occurs, so a file has to list
    # lines 0 to 2999 first for these lines to have these numbers.
    COLLIDING = [[2203, 1850, 2919], [2816, 1674, 1374]].freeze
    private_constant(:FILE, :COLLIDING)

    def test_finds_the_lines_a_snippet_covers
      assert_equal([6..7], places("x = 1 # TODO\ny = 2"))
    end

    def test_ignores_leading_whitespace_in_the_snippet_and_the_file
      assert_equal([6..7], places("        x = 1 # TODO\n\t  y = 2\n"))
    end

    def test_keeps_trailing_whitespace
      assert_empty(places("y = 2 "))
    end

    def test_finds_nothing_where_the_snippet_does_not_occur
      assert_empty(places("x = 1 # TODO\nz = 3"))
    end

    def test_finds_nothing_where_the_lines_occur_but_not_in_a_row_like_the_snippet
      assert_empty(places("y = 2\nx = 1 # TODO"))
    end

    def test_finds_nothing_for_a_snippet_longer_than_the_file
      assert_empty(SnippetIndex.new("a\nb\n").places(Snippet.new("a\nb\nc")))
    end

    def test_finds_the_first_two_places_of_a_snippet_that_occurs_more_than_once
      assert_equal([2..2, 6..6], places("x = 1 # TODO"))
      assert_equal([1..2, 2..3], SnippetIndex.new("a\na\na\na\n").places(Snippet.new("a\na")))
    end

    def test_tells_lines_apart_that_differ_only_after_their_first_line
      assert_equal([3..4], SnippetIndex.new("a\nb\na\nc\na\nd\n").places(Snippet.new("a\nc")))
    end

    def test_compares_snippets_of_different_lengths_in_one_file
      index = SnippetIndex.new(FILE)

      assert_equal(
        [[1..1], [2..3], [6..8]],
        ["def a", "x = 1 # TODO\nend", "x = 1 # TODO\ny = 2\nend"].map do |text|
          index.places(Snippet.new(text))
        end
      )
    end

    def test_finds_only_the_runs_that_are_equal_when_two_runs_hash_alike
      index = SnippetIndex.new(numbered_lines(0...3000, *COLLIDING))

      assert_equal(*COLLIDING.map { RollingHash.new(it).of(0, 3) })
      assert_equal([[3001..3003], [3004..3006]], COLLIDING.map { index.places(Snippet.new(numbered_lines(it))) })
    end

    def test_reads_a_crlf_snippet_as_lf
      assert_equal([6..7], places("x = 1 # TODO\r\ny = 2\r\n"))
    end

    def test_an_empty_snippet_is_an_error
      error = assert_raises(Error) { Snippet.new("") }

      assert_equal("an empty snippet: copy into it the lines that hold the alibi's match", error.message)
    end

    def test_is_one_hash_key_with_a_snippet_of_the_same_lines
      keys = { Snippet.new("  a\nb") => 1, Snippet.new("a\nc") => 2 }

      assert_equal([1, nil], [keys[Snippet.new("a\r\nb\n")], keys[Snippet.new("b\na")]])
    end

    def test_shows_its_first_line_quoted_without_its_indent
      assert_equal('"x = 1 # TODO"', Snippet.new("  x = 1 # TODO\n  y = 2").to_s)
    end

    private def numbered_lines(*numbers)
      numbers.sum("") { |run| run.sum("") { "l#{it}\n" } }
    end

    private def places(text)
      SnippetIndex.new(FILE).places(Snippet.new(text))
    end
  end
end
