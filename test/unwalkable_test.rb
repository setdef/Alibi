# frozen_string_literal: true

require "test_helper"

module Alibi
  class UnwalkableTest < Minitest::Test
    def test_is_an_error_that_says_how_many_matches_have_no_alibi_and_gives_the_command_line_for_the_first
      error = Unwalkable.new("todo.kdl", 2, "lib/a.rb:2:5", "standard input isn't a terminal", windows: false)

      assert_kind_of(Error, error)
      assert_equal(
        "alibi add walks each match with no alibi only at a terminal, and standard input isn't a terminal: todo.kdl " \
          "has 2 matches with no alibi, so add them one at a time, starting with the first: " \
          "alibi add todo.kdl lib/a.rb:2:5",
        error.message
      )
    end

    def test_says_to_add_the_one_match_when_there_is_one
      error = Unwalkable.new("todo.kdl", 1, "lib/a.rb:2:5", "--no-input was passed", windows: false)

      assert_equal(
        "alibi add walks each match with no alibi only at a terminal, and --no-input was passed: todo.kdl has " \
          "1 match with no alibi, so add it: alibi add todo.kdl lib/a.rb:2:5",
        error.message
      )
    end

    def test_writes_the_alibi_file_as_a_file_word_in_both_places
      error = Unwalkable.new("my todos.kdl", 1, "lib/a.rb:2:5", "--no-input was passed", windows: true)

      assert_includes(
        error.message,
        %(: "my todos.kdl" has 1 match with no alibi, so add it: alibi add "my todos.kdl" )
      )
    end
  end
end
