# frozen_string_literal: true

require "test_helper"

module Alibi
  class AnswerTest < Minitest::Test
    def test_keeps_each_lines_own_spacing_and_trims_the_whitespace_that_ends_the_whole_answer
      assert_equal("  Tried A.  \n\n    Then B.", answer("  Tried A.  \n\n    Then B.  \n\n \t\n").to_s)
    end

    def test_reads_each_crlf_as_lf_and_keeps_a_cr_that_no_lf_follows
      assert_equal("a\nb\rc", answer("a\r\nb\rc\r\n").to_s)
    end

    def test_drops_a_byte_order_mark_that_starts_the_text
      assert_equal("Tried A.", answer("\xEF\xBB\xBFTried A.\r\n".b).to_s)
    end

    def test_a_byte_order_mark_alone_is_an_empty_answer
      assert_predicate(answer("\xEF\xBB\xBF\r\n".b), :empty?)
    end

    def test_drops_only_the_byte_order_mark_that_starts_the_text
      assert_equal("a\uFEFFb", answer("\uFEFFa\uFEFFb").to_s)
    end

    def test_a_byte_order_mark_does_not_hide_a_comment_line_from_dropping_comments
      text = answer("\uFEFF# a comment\nTried A.\n").without_comments("#").to_s

      assert_equal("Tried A.", text)
    end

    def test_keeps_text_that_is_not_ascii
      assert_equal("café — 日本語", answer("café — 日本語\n").to_s)
    end

    def test_trims_whitespace_that_is_not_ascii_at_the_end
      assert_equal("a", answer("a 　\n").to_s)
    end

    def test_nothing_or_whitespace_alone_is_empty
      ["", "\n", " \t\r\n\n"].each { |bytes| assert_predicate(answer(bytes), :empty?, bytes.inspect) }
    end

    def test_an_answer_with_a_word_is_not_empty
      refute_predicate(answer("x"), :empty?)
    end

    def test_drops_each_line_that_starts_with_the_comment_marker_when_given_one
      text = answer("Tried A.\n# a comment\n  # not a comment\n#\nThen B.\n# last\n").without_comments("#").to_s

      assert_equal("Tried A.\n  # not a comment\nThen B.", text)
    end

    def test_says_a_line_starts_with_a_marker_as_dropping_comments_reads_the_lines
      assert(answer("Tried A.\n# a comment\n").marked_with?("#"))
      assert(answer("\uFEFF# a comment").marked_with?("#"))
      assert(answer("Tried A.\r\n; second").marked_with?(";"))
    end

    def test_says_no_line_starts_with_a_marker_after_whitespace_inside_a_line_or_in_no_text
      refute(answer("Tried A.\n  # not a comment\nThen # B.").marked_with?("#"))
      refute(answer("").marked_with?("#"))
    end

    def test_a_line_that_starts_with_a_hash_is_an_answer_until_comments_are_dropped
      assert_equal("# Heading\ntext", answer("# Heading\ntext\n").to_s)
    end

    def test_only_comments_make_an_empty_answer
      assert_predicate(answer("\n# one\n# two\n").without_comments("#"), :empty?)
    end

    def test_dropping_comments_from_bytes_that_are_not_utf8_is_an_error
      assert_raises(Error) { answer("# \xFF\n").without_comments("#") }
    end

    def test_bytes_that_are_not_utf8_are_an_error_that_names_where_they_came_from
      error = assert_raises(Error) { answer("bad \xFF\n", source: "answers/why.txt").to_s }

      assert_equal("the answer in answers/why.txt isn't UTF-8 text", error.message)
    end

    def test_the_text_is_utf8_whatever_encoding_the_bytes_were_labeled_with
      assert_equal(Encoding::UTF_8, answer("caf\xC3\xA9".b).to_s.encoding)
    end

    private def answer(bytes, source: "standard input")
      Answer.new(bytes, source:)
    end
  end
end
