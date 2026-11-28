# frozen_string_literal: true

require "test_helper"

class LineSpanTest < Minitest::Test
  def test_one_line_is_written_in_the_singular
    assert_equal("line 3", Alibi::LineSpan.new(3..3).to_s)
  end

  def test_more_lines_are_written_from_the_first_to_the_last
    assert_equal("lines 2 to 5", Alibi::LineSpan.new(2..5).to_s)
  end
end
