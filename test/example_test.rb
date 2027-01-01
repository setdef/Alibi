# frozen_string_literal: true

require "test_helper"

module Alibi
  class ExampleTest < Minitest::Test
    TEXT = <<~KDL
      // Bans TODO, in every form
      // that Ruby reads.
      //
      //   An indented line stays indented.
      // A line with no space after the marker:
      //no space
      files "lib/**/*.rb"
      pattern #"TODO\\b"#
    KDL
    private_constant(:TEXT)

    def test_its_glob_and_its_pattern_are_those_of_its_alibi_file
      example = Example.new("todo-never", TEXT)

      assert_equal("lib/**/*.rb", example.glob)
      assert_equal("TODO\\b", example.pattern)
    end

    def test_it_has_a_glob_and_a_pattern_only_when_both_are_its_own
      example = Example.new("todo-never", TEXT)

      assert(example.has?("lib/**/*.rb", "TODO\\b"))
      refute(example.has?("src/**/*.rb", "TODO\\b"))
      refute(example.has?("lib/**/*.rb", "TODO"))
    end

    def test_it_has_no_glob_and_pattern_that_are_missing
      refute(Example.new("todo-never", TEXT).has?(nil, nil))
    end

    def test_its_about_is_its_opening_comment_with_the_markers_off_and_the_lines_kept
      about = Example.new("todo-never", TEXT).about

      assert_equal(
        "Bans TODO, in every form\nthat Ruby reads.\n\n  An indented line stays indented.\n" \
          "A line with no space after the marker:\nno space",
        about
      )
    end

    def test_its_about_is_only_the_comment_before_the_first_node
      text = "// Bans X.\nfiles \"a\"\n// Not about.\npattern \"x\"\n"

      assert_equal("Bans X.", Example.new("x-never", text).about)
    end

    def test_an_example_with_no_pattern_is_an_error
      error = assert_raises(Error) { Example.new("x-never", "// Bans X.\nfiles \"a\"\n") }

      assert_equal("no `pattern` node: add one, with a regexp", error.message)
    end

    def test_an_example_holds_only_a_glob_and_a_pattern
      text = "// Bans X.\nfiles \"a\"\npattern \"x\"\nalibi \"a\" {\n}\n"
      error = assert_raises(Error) { Example.new("x-never", text) }

      assert_equal("unknown node `alibi`: an example has only `files` and `pattern`", error.message)
    end

    def test_an_example_is_written_by_hand_and_has_no_format_node
      assert_equal("a", Example.new("x-never", "// Bans X.\nfiles \"a\"\npattern \"x\"\n").glob)
      assert_raises(Error) { Example.new("x-never", "format 1\nfiles \"a\"\npattern \"x\"\n") }
    end
  end
end
