# frozen_string_literal: true

require "test_helper"

class ReasonTest < Minitest::Test
  def test_a_reason_with_a_word_is_not_blank
    refute_predicate(Alibi::Reason.new("  Waits on #12.\n"), :blank?)
  end

  def test_a_reason_of_whitespace_alone_is_blank
    ["", " ", "\n\t \r\n", "\u00A0\u3000", "\u2028"].each do |text|
      assert_predicate(Alibi::Reason.new(text), :blank?, text.inspect)
    end
  end

  def test_reasons_that_differ_only_in_whitespace_are_equal
    reason = Alibi::Reason.new("Waits on #12,\n    which ships in 2027.")

    assert_equal(Alibi::Reason.new(" Waits  on #12, which\tships in 2027.\n").hash, reason.hash)
    assert(reason.eql?(Alibi::Reason.new("Waits on #12, which ships in 2027.")))
  end

  def test_reasons_with_other_words_are_not_equal
    refute(Alibi::Reason.new("Waits on #12.").eql?(Alibi::Reason.new("Waits on #13.")))
  end

  def test_case_and_punctuation_count
    refute(Alibi::Reason.new("Waits on #12.").eql?(Alibi::Reason.new("waits on #12")))
  end
end
