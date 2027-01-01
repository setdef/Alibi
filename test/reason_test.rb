# frozen_string_literal: true

require "test_helper"

module Alibi
  class ReasonTest < Minitest::Test
    def test_reasons_that_differ_only_in_whitespace_are_equal
      reason = Reason.new("Waits on #12,\n    which ships in 2027.")

      assert_equal(Reason.new(" Waits  on #12, which\tships in 2027.\n").hash, reason.hash)
      assert(reason.eql?(Reason.new("Waits on #12, which ships in 2027.")))
    end

    def test_reasons_with_other_words_are_not_equal
      refute(Reason.new("Waits on #12.").eql?(Reason.new("Waits on #13.")))
    end

    def test_case_and_punctuation_count
      refute(Reason.new("Waits on #12.").eql?(Reason.new("waits on #12")))
    end
  end
end
