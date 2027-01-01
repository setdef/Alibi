# frozen_string_literal: true

require "sealed_example"
require "test_helper"

module Alibi
  class SealTest < Minitest::Test
    def test_is_the_digest_that_the_design_gives_for_its_example
      assert_equal(SealedExample::DIGEST, Seal.new(SealedExample::ABOVE).to_s)
    end

    def test_is_sha256_and_the_lowercase_hexadecimal_digest
      assert_match(/\Asha256:[0-9a-f]{64}\z/, Seal.new("").to_s)
    end

    def test_reads_each_crlf_as_lf
      assert_equal(Seal.new("a\nb\n").to_s, Seal.new("a\r\nb\r\n").to_s)
    end

    def test_keeps_a_cr_that_no_lf_follows
      refute_equal(Seal.new("a\nb\n").to_s, Seal.new("a\rb\n").to_s)
    end

    def test_changes_with_any_byte_of_the_text
      refute_equal(Seal.new("a\n").to_s, Seal.new("a \n").to_s)
    end

    def test_reads_text_that_is_not_utf8_by_its_bytes
      assert_match(/\Asha256:/, Seal.new("a\xFFb\n".b).to_s)
    end

    def test_is_not_the_digest_of_the_text_alone
      refute_equal(Digest::SHA256.hexdigest("a\n"), Seal.new("a\n").to_s.delete_prefix("sha256:"))
    end

    def test_writes_its_node_as_the_last_line_of_the_text_after_a_blank_line
      assert_equal(SealedExample::FILE, Seal.new(SealedExample::ABOVE).sealed)
    end
  end
end
