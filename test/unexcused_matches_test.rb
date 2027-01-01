# frozen_string_literal: true

require "test_helper"

module Alibi
  class UnexcusedMatchesTest < Minitest::Test
    FIRST = Match.new(path: "lib/a.rb", line: 2, text: "x # TODO", column: 5)
    SECOND = Match.new(path: "lib/a.rb", line: 7, text: "y # TODO")
    private_constant(:FIRST, :SECOND)

    def test_has_none_when_every_match_has_an_alibi
      assert_predicate(UnexcusedMatches.new([]), :none?)
    end

    def test_has_some_when_a_match_has_no_alibi
      refute_predicate(UnexcusedMatches.new([FIRST]), :none?)
    end

    def test_takes_each_match_in_order_with_how_many_are_left_counting_it
      taken = UnexcusedMatches.new([FIRST, SECOND]).to_enum(:each).map { |match, left| [match.address, left] }

      assert_equal([["lib/a.rb:2:5", 2], ["lib/a.rb:7:1", 1]], taken)
    end

    def test_refuses_with_how_many_there_are_and_the_command_line_for_the_first
      matches = UnexcusedMatches.new([FIRST, SECOND])
      error = matches.refusal("todo.kdl", "--no-input was passed")

      assert_kind_of(Unwalkable, error)
      assert_includes(error.message, "todo.kdl has 2 matches with no alibi, so add them one at a time")
      assert_operator(error.message, :end_with?, "alibi add todo.kdl lib/a.rb:2:5")
    end
  end
end
