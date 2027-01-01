# frozen_string_literal: true

require "test_helper"

module Alibi
  class UsageErrorTest < Minitest::Test
    def test_a_message_is_one_fault
      error = UsageError.new("Invalid flag `--bogus`: no such flag")

      assert_equal(["Invalid flag `--bogus`: no such flag"], error.faults)
      assert_equal("Invalid flag `--bogus`: no such flag", error.message)
    end

    def test_several_faults_are_apart_in_its_faults_and_a_line_each_in_its_message
      error = UsageError.new("one", "two")

      assert_equal(%w[one two], error.faults)
      assert_equal("one\ntwo", error.message)
    end

    def test_a_fault_that_holds_a_line_break_is_still_one_fault
      assert_equal(["a\nb"], UsageError.new("a\nb").faults)
    end

    def test_it_explains_itself_to_standard_error_as_a_line_for_each_fault_and_then_the_hint
      hint = Object.new.tap { |spec| spec.define_singleton_method(:hint) { |words| "hint for #{words.join(' ')}" } }
      err = StringIO.new
      UsageError.new("one", "two").explain_to(err, hint, %w[init a.kdl])

      assert_equal("alibi: one\nalibi: two\nalibi: hint for init a.kdl\n", err.string)
    end

    def test_raise_takes_one_fault_as_its_message
      error = assert_raises(UsageError) { raise(UsageError, "bad") }

      assert_equal(["bad"], error.faults)
    end
  end
end
