# frozen_string_literal: true

require "test_helper"

module Alibi
  class CommentCharacterTest < Minitest::Test
    def test_is_a_hash_when_no_line_of_the_texts_starts_with_one
      assert_equal("#", CommentCharacter.new(["Tried A.\n  # kept", "lib/a.rb:2: x # TODO"]).to_s)
    end

    def test_is_the_first_character_of_the_list_that_starts_no_line_of_any_text
      texts = ["# one\nTried A.", "; two", "x\n@ three"]

      assert_equal("!", CommentCharacter.new(texts).to_s)
    end

    def test_goes_through_each_character_of_the_list_in_order
      expected = %w[# ; @ ! $ % ^ & | :]
      chosen = expected.each_index.map do |taken|
        CommentCharacter.new(expected[0, taken].map { |character| "#{character} taken" }).to_s
      end

      assert_equal(expected, chosen)
    end

    def test_reads_each_text_as_an_answer_is_read_so_a_byte_order_mark_and_a_crlf_do_not_hide_a_line
      assert_equal(";", CommentCharacter.new(["\uFEFF# first"]).to_s)
      assert_equal(";", CommentCharacter.new(["Tried A.\r\n# second\r\n"]).to_s)
    end

    def test_a_character_after_whitespace_or_inside_a_line_starts_no_line
      assert_equal("#", CommentCharacter.new(["  # indented\nTried # A."]).to_s)
    end

    def test_no_texts_leave_the_first_character
      assert_equal("#", CommentCharacter.new([]).to_s)
    end

    def test_refuses_when_each_character_of_the_list_starts_a_line_and_names_them
      texts = %w[# ; @ ! $ % ^ & | :].map { |character| "#{character} line" }
      error = assert_raises(NoCommentCharacter) { CommentCharacter.new(texts).to_s }

      assert_kind_of(Error, error)
      assert_equal(
        "a line of the text that the editor's file starts with starts with each of # ; @ ! $ % ^ & | :, so no " \
          "character is left to mark a comment line",
        error.message
      )
    end
  end
end
