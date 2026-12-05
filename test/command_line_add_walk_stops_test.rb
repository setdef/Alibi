# frozen_string_literal: true

require "add_walk_fixtures"

# What ends the walk of `alibi add FILE` before its last match: Ctrl-C, an editor that failed, and a question that no
# editor can ask. Each keeps the alibis already written, and leaves no half of one.
class CommandLineAddWalkStopsTest < Minitest::Test
  include AddWalkFixtures

  def test_ctrl_c_ends_the_walk_with_130_and_keeps_the_alibis_written
    assert_equal(130, walk(launch: interrupted_after(*texts(1), *texts(2)[0, 2])))
    assert_equal(written_for(1), written)
  end

  def test_ctrl_c_says_so_on_standard_error_and_leaves_no_file_beside_the_alibi_file
    walk(launch: interrupted_after(*texts(1)))

    assert_equal("alibi: interrupted\n", @err.string)
    assert_empty(Dir.children(@folder) - %w[todo.kdl])
  end

  def test_an_editor_that_fails_ends_the_walk_with_2_and_keeps_the_alibis_written
    assert_equal(2, walk(launch: EditorFailingAfter.new(texts(1))))
    assert_equal(written_for(1), written)
  end

  def test_an_editor_that_fails_says_that_nothing_was_written_for_its_match_and_that_the_alibi_before_it_stays
    walk(launch: EditorFailingAfter.new(texts(1)))

    assert_equal(
      "alibi: nothing was written for lib/a.rb:5:11, since the editor `vim` ended with status 1; " \
        "todo.kdl keeps the 1 alibi that this walk added before it\n",
      @err.string
    )
  end

  def test_an_editor_that_fails_after_two_alibis_says_that_both_stay
    walk(launch: EditorFailingAfter.new([*texts(1), *texts(2)]))

    assert_equal(
      "alibi: nothing was written for lib/a.rb:5:18, since the editor `vim` ended with status 1; " \
        "todo.kdl keeps the 2 alibis that this walk added before it\n",
      @err.string
    )
  end

  def test_an_editor_that_fails_at_the_first_match_says_that_the_walk_had_added_no_alibi
    assert_equal(2, walk(launch: EditorFailingAfter.new([])))
    assert_equal(
      "alibi: nothing was written for lib/a.rb:1:20, since the editor `vim` ended with status 1; " \
        "this walk had added no alibi before it\n",
      @err.string
    )
  end

  def test_an_editor_that_fails_in_a_walk_names_the_alibi_file_as_the_command_line_gave_it
    write("sub dir/todo.kdl", written)
    run_with("add", "sub dir/todo.kdl", terminal: true, launch: EditorFailingAfter.new(texts(1)))

    assert_includes(@err.string, "sub dir/todo.kdl keeps the 1 alibi that this walk added before it")
  end

  def test_with_no_editor_the_first_question_of_the_first_match_is_the_next_question
    assert_equal(2, walk(visual: nil))
    assert_includes(@err.string, "Question 1 of 4, `tried`, has no answer yet, since neither VISUAL nor EDITOR is set")
  end

  def test_the_next_question_of_a_walk_with_no_editor_gives_the_command_line_for_the_first_match
    walk(visual: nil)

    assert_includes(@err.string, "run alibi add todo.kdl lib/a.rb:1:20 --tried-file PATH")
  end

  # An editor that writes each text it is given, and ends the command with Ctrl-C when it has none left.
  private def interrupted_after(*texts)
    RecordingLaunch.new do |path|
      raise(Interrupt) if texts.empty?

      File.write(path, "#{texts.shift}\n")
    end
  end
end
