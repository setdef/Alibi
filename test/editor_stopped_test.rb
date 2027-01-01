# frozen_string_literal: true

require "test_helper"

module Alibi
  class EditorStoppedTest < Minitest::Test
    def test_is_a_stop_that_says_which_editor_ended_with_which_status_and_that_nothing_was_written
      error = EditorStopped.new("vim", 1)

      assert_kind_of(Stopped, error)
      assert_equal(["nothing was written, since the editor `vim` ended with status 1"], error.faults)
    end

    def test_in_a_walk_it_says_nothing_was_written_for_the_match_and_then_what_the_walk_kept
      error = EditorStopped.new("code --wait", 2).in_walk("lib/a.rb:5:11", "todo.kdl keeps 2 alibis")

      assert_kind_of(Stopped, error)
      assert_equal(
        [
  "nothing was written for lib/a.rb:5:11, since the editor `code --wait` ended with status 2; " \
    "todo.kdl keeps 2 alibis",
  ],
        error.faults
      )
    end
  end
end
