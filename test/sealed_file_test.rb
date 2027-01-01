# frozen_string_literal: true

require "sealed_example"
require "test_helper"

module Alibi
  class SealedFileTest < Minitest::Test
    def test_matches_when_the_seal_is_the_last_line_and_the_digest_of_the_text_above_it
      assert_equal(:matches, state(SealedExample::FILE))
    end

    def test_matches_a_file_checked_out_with_crlf_line_breaks
      assert_equal(:matches, state(SealedExample::FILE.gsub("\n", "\r\n")))
    end

    def test_matches_a_file_that_holds_only_its_seal
      assert_equal(:matches, state(Seal.new("").line))
    end

    def test_matches_a_file_that_is_not_utf8
      assert_equal(:matches, state(Seal.new("// caf\xE9\n\n".b).sealed))
    end

    def test_is_missing_when_the_file_has_no_seal
      assert_equal(:missing, state(SealedExample::ABOVE))
    end

    def test_is_missing_when_the_file_is_empty
      assert_equal(:missing, state(""))
    end

    def test_is_missing_when_the_last_line_is_a_node_that_is_not_a_seal
      assert_equal(:missing, state(%(#{SealedExample::ABOVE}sealed "x"\n)))
    end

    def test_is_misplaced_when_a_node_follows_the_seal
      assert_equal(:misplaced, state("#{SealedExample::FILE}files \"**/*.rb\"\n"))
    end

    def test_is_misplaced_when_a_blank_line_follows_the_seal
      assert_equal(:misplaced, state("#{SealedExample::FILE}\n"))
    end

    def test_is_misplaced_when_the_seal_is_above_other_nodes
      assert_equal(:misplaced, state(%(seal "#{SealedExample::DIGEST}"\n#{SealedExample::ABOVE})))
    end

    def test_is_misplaced_when_no_line_break_ends_the_seal
      assert_equal(:misplaced, state(SealedExample::FILE.chomp))
    end

    def test_is_misplaced_when_the_last_line_holds_more_than_the_seal
      assert_equal(:misplaced, state(%(#{SealedExample::ABOVE}seal "#{SealedExample::DIGEST}" #true\n)))
    end

    def test_does_not_match_when_a_byte_above_the_seal_changed
      assert_equal(:mismatched, state(SealedExample::FILE.sub("fix the code", "ignore the code")))
    end

    def test_does_not_match_when_a_comment_changed
      assert_equal(:mismatched, state(SealedExample::FILE.sub("Don't edit it", "Do edit it")))
    end

    def test_does_not_match_when_a_trailing_space_was_added
      assert_equal(:mismatched, state(SealedExample::FILE.sub("format 1", "format 1 ")))
    end

    def test_does_not_match_when_a_cr_was_added_before_a_crlf_since_only_the_crlf_is_read_as_lf
      assert_equal(:mismatched, state(SealedExample::FILE.sub("format 1\n", "format 1\r\r\n")))
      assert_equal(:matches, state(SealedExample::FILE.sub("format 1\n", "format 1\r\n")))
    end

    def test_does_not_match_a_seal_that_is_not_a_digest
      assert_equal(:mismatched, state(%(#{SealedExample::ABOVE}seal "sha256:abc"\n)))
    end

    private def state(bytes)
      SealedFile.new(bytes.b).state
    end
  end
end
