# frozen_string_literal: true

require "test_helper"

module Alibi
  class FaultsTest < Minitest::Test
    def test_is_an_error_whose_faults_are_the_ones_it_was_given_in_order
      error = Faults.new("a.kdl: one", "a.kdl: two")

      assert_kind_of(Error, error)
      assert_equal(["a.kdl: one", "a.kdl: two"], error.faults)
    end

    def test_its_message_is_its_faults_one_to_a_line
      assert_equal("a.kdl: one\na.kdl: two", Faults.new("a.kdl: one", "a.kdl: two").message)
    end

    def test_a_next_question_is_faults
      assert_kind_of(Faults, NextQuestion.new("Question 1:", "  Why?"))
    end

    def test_the_faults_it_gives_cannot_change_the_ones_it_holds
      error = Faults.new("one")
      error.faults << "two"

      assert_equal(["one"], error.faults)
    end
  end
end
