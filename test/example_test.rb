# frozen_string_literal: true

require "test_helper"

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
    example = Alibi::Example.new("todo-never", TEXT)

    assert_equal("lib/**/*.rb", example.glob)
    assert_equal("TODO\\b", example.pattern)
  end

  def test_its_about_is_its_opening_comment_with_the_markers_off_and_the_lines_kept
    about = Alibi::Example.new("todo-never", TEXT).about

    assert_equal(
      "Bans TODO, in every form\nthat Ruby reads.\n\n  An indented line stays indented.\n" \
        "A line with no space after the marker:\nno space",
      about
    )
  end

  def test_its_about_is_only_the_comment_before_the_first_node
    text = "// Bans X.\nfiles \"a\"\n// Not about.\npattern \"x\"\n"

    assert_equal("Bans X.", Alibi::Example.new("x-never", text).about)
  end

  def test_an_example_that_is_not_an_alibi_file_is_an_error
    assert_raises(Alibi::Error) { Alibi::Example.new("x-never", "// Bans X.\nfiles \"a\"\n") }
  end
end
