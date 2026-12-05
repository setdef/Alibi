# frozen_string_literal: true

require "add_fixtures"

# `alibi add FILE PATH:LINE`, which writes an alibi for one match after four questions.
class CommandLineAddTest < Minitest::Test
  include AddFixtures

  def test_writes_the_alibi_with_each_answer_from_its_file_into_the_alibi_file_sealed
    assert_equal(0, add)
    assert_equal(Alibi::Formats.one.write(alibi_file(alibi(SNIPPET))), written)
    assert_empty(@err.string)
  end

  def test_says_which_alibi_it_added_by_its_id_and_the_match_and_the_command_that_checks_it
    add

    assert_equal(
      "added the alibi #{AlibiIds.id(SNIPPET)} for lib/a.rb:1:20 to todo.kdl; to check it, run alibi todo.kdl\n",
      @out.string
    )
  end

  def test_the_alibi_file_it_wrote_excuses_the_match_in_a_check
    add
    @out.truncate(0)
    @out.rewind

    assert_equal(1, run_with("todo.kdl"))
    assert_equal(
      "todo.kdl: failed: 2 matches in 1 file: fix the code, or run alibi add todo.kdl PATH:LINE for each match " \
        "with no alibi\n" \
        "lib/a.rb:5: def tax # TODO # TODO\nlib/a.rb:5: def tax # TODO # TODO\n",
      @out.string
    )
  end

  def test_writes_the_occurrence_of_a_match_that_shares_its_line
    assert_equal(0, add("lib/a.rb:5:18"))
    assert_equal(Alibi::Formats.one.write(alibi_file(alibi("def tax # TODO # TODO", occurrence: 2))), written)
  end

  def test_takes_an_answer_from_standard_input_for_a_dash
    flags = answer_flags.each_slice(2).flat_map { |flag, path| [flag, flag.include?("evidence") ? "-" : path] }

    assert_equal(0, run_with("add", "todo.kdl", "lib/a.rb:1", *flags, stdin: "Issue #12.\n"))
    assert_equal(Alibi::Formats.one.write(alibi_file(alibi(SNIPPET))), written)
  end

  def test_puts_the_new_alibi_after_the_alibis_that_were_there
    other = alibi("def tax # TODO # TODO", answers: ANSWERS.merge(reason: "Another."), occurrence: 1)
    write("todo.kdl", Alibi::Formats.one.write(alibi_file(other)))

    assert_equal(0, add)
    assert_equal(Alibi::Formats.one.write(alibi_file(other, alibi(SNIPPET))), written)
  end

  def test_asks_each_question_in_the_editor_in_turn_when_standard_input_is_a_terminal
    texts = ANSWERS.values
    launch = RecordingLaunch.new { |path| File.write(path, "#{texts.shift}\n") }

    assert_equal(0, run_with("add", "todo.kdl", "lib/a.rb:1", terminal: true, launch:))
    assert_equal(%w[tried evidence unfixable reason], edited(launch))
    assert_equal(Alibi::Formats.one.write(alibi_file(alibi(SNIPPET))), written)
  end

  def test_shows_the_match_in_the_editors_file_of_each_question_as_comment_lines_above_the_question
    launch = RecordingLaunch.new { |path| File.write(path, "#{ANSWERS[:tried]}\n") }
    run_with("add", "todo.kdl", "lib/a.rb:1", terminal: true, launch:)

    assert_equal(["\n", "# lib/a.rb:1: #{SNIPPET}\n", "#\n"], launch.seen.first.lines.first(3))
    assert_equal([true] * 4, launch.seen.map { |seen| seen.lines[1] == "# lib/a.rb:1: #{SNIPPET}\n" })
  end

  def test_a_match_from_a_file_with_control_characters_stays_one_comment_line_that_is_no_part_of_the_answer
    @projects = MemoryProject.new(["lib/a.rb", "x # TODO \e]0;pwn\a\u202E\u2028# TODO again\n"])
    launch = RecordingLaunch.new
    run_with("add", "todo.kdl", "lib/a.rb:1:5", terminal: true, launch:)
    shown = launch.seen.first.lines[1]

    assert_equal("# lib/a.rb:1: x # TODO \\x1B]0;pwn\\x07\\xE2\\x80\\xAE\\xE2\\x80\\xA8# TODO again\n", shown)
  end

  def test_asks_in_the_editor_only_the_questions_that_no_flag_answers
    launch = RecordingLaunch.new { |path| File.write(path, "#{ANSWERS[:reason]}\n") }
    flags = answer_flags(ANSWERS.except(:reason))

    assert_equal(0, run_with("add", "todo.kdl", "lib/a.rb:1", *flags, terminal: true, launch:))
    assert_equal(["reason"], edited(launch))
  end

  def test_help_for_add_is_printed_with_nothing_written
    before = written

    assert_equal(0, run_with("add", "--help"))
    assert_includes(@out.string, "Usage: alibi add")
    assert_equal(before, written)
  end

  def test_help_beside_a_flag_given_twice_is_the_help_of_add_since_help_added_to_the_end_of_anything_is_help
    before = written

    assert_equal(0, run_with("add", "--help", "--tried-file", "a", "--tried-file", "b"))
    assert_includes(@out.string, "Usage: alibi add")
    assert_equal([before, ""], [written, @err.string])
  end

  # The name of each question that the editor was opened for, in order.
  private def edited(launch)
    launch.started.map { |words| File.basename(words.last, ".txt") }
  end
end
