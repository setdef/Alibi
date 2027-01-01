# frozen_string_literal: true

require "stringio"
require "test_helper"

module Alibi
  class ErrorLinesTest < Minitest::Test
    def test_writes_a_line_for_each_fault_in_order
      err = StringIO.new

      ErrorLines.new(%w[first second]).write(err)

      assert_equal("alibi: first\nalibi: second\n", err.string)
    end

    def test_shows_a_line_break_and_a_control_character_in_a_fault_as_an_escape
      err = StringIO.new

      ErrorLines.new(["a\nb", "c\e[2J"]).write(err)

      assert_equal("alibi: a\\x0Ab\nalibi: c\\x1B[2J\n", err.string)
    end

    def test_writes_nothing_for_no_fault
      err = StringIO.new

      ErrorLines.new([]).write(err)

      assert_empty(err.string)
    end
  end
end
