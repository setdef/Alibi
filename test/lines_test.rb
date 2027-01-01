# frozen_string_literal: true

require "test_helper"

module Alibi
  class LinesTest < Minitest::Test
    def test_numbers_the_line_that_holds_an_offset_from_one
      lines = Lines.new("one\ntwo\nthree")

      assert_equal([1, 1, 1, 2, 3, 3], [0, 2, 3, 4, 8, 12].map { lines.number(it) })
    end

    def test_gives_the_line_that_holds_an_offset_without_its_line_break
      lines = Lines.new("one\ntwo\nthree")

      assert_equal(%w[one two three], [1, 5, 9].map { lines.at(it) })
    end

    def test_counts_offsets_in_bytes_not_characters
      lines = Lines.new("é\n日本\nz")

      assert_equal([1, 2, 3], [0, 3, 10].map { lines.number(it) })
      assert_equal(%w[é 日本 z], [0, 3, 10].map { lines.at(it) })
    end

    def test_an_offset_at_the_end_of_a_text_that_ends_with_a_line_break_is_on_the_line_after_it
      lines = Lines.new("one\n")

      assert_equal(2, lines.number(4))
      assert_equal("", lines.at(4))
    end

    def test_an_offset_at_the_end_of_a_text_that_ends_without_a_line_break_is_on_its_last_line
      lines = Lines.new("one\ntwo")

      assert_equal(2, lines.number(7))
      assert_equal("two", lines.at(7))
    end

    def test_numbers_the_column_of_an_offset_on_its_line_from_one
      lines = Lines.new("one\ntwo\r\nthree")

      assert_equal([1, 3, 4, 1, 3, 4, 1, 6], [0, 2, 3, 4, 6, 7, 9, 14].map { lines.column(it) })
    end

    def test_counts_columns_in_characters_not_bytes
      lines = Lines.new("é\n日本x")

      assert_equal([1, 2, 1, 2, 3, 4], [0, 2, 3, 6, 9, 10].map { lines.column(it) })
    end

    def test_the_column_at_the_end_of_a_text_is_after_its_last_character
      assert_equal(4, Lines.new("one").column(3))
      assert_equal(1, Lines.new("one\n").column(4))
      assert_equal(1, Lines.new("").column(0))
    end

    def test_an_empty_text_has_one_empty_line
      lines = Lines.new("")

      assert_equal([1, ""], [lines.number(0), lines.at(0)])
    end
  end
end
