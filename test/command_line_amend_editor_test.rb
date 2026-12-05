# frozen_string_literal: true

require "amend_fixtures"

# `alibi amend` on a terminal, where an editor asks each question that no flag answers, from the old answer.
class CommandLineAmendEditorTest < Minitest::Test
  include AmendFixtures

  def test_opens_the_editor_for_each_question_that_no_flag_answers_in_turn_with_the_old_answer_above_the_text
    launch = RecordingLaunch.new
    amend(*new_answer_flags(NEW_ANSWERS.slice(:evidence)), terminal: true, launch:)
    starts = launch.seen.map { |seen| seen.lines.first.chomp }

    assert_equal([ANSWERS[:tried], ANSWERS[:unfixable], ANSWERS[:reason]], starts)
  end

  def test_the_template_shows_the_alibi_by_its_id_and_path_as_a_comment_line_above_each_question
    launch = RecordingLaunch.new
    amend(terminal: true, launch:)

    assert_equal([true] * 4, launch.seen.map { |seen| seen.include?("\n# alibi #{total_id} lib/a.rb\n#\n# ") })
  end

  def test_an_editor_that_leaves_an_old_answer_with_a_line_that_starts_with_a_hash_changes_nothing
    write("todo.kdl", Alibi::Formats.one.write(commented(ANSWERS.merge(tried: "Split total.\n# not a comment\nThen."))))
    before = written

    assert_equal(2, amend(terminal: true, launch: RecordingLaunch.new))
    assert_includes(@err.string, "no answer of the alibi #{total_id} changed, so nothing was written")
    assert_equal(before, written)
  end

  def test_the_answers_that_an_editor_leaves_alone_keep_each_line_that_starts_with_a_hash
    tried = "Split total.\n# not a comment\nThen."
    write("todo.kdl", Alibi::Formats.one.write(commented(ANSWERS.merge(tried:))))
    launch = RecordingLaunch.new { |path| File.write(path, "Edited.\n") if File.basename(path) == "reason.txt" }

    assert_equal(0, amend(terminal: true, launch:))
    assert_equal(Alibi::Formats.one.write(commented(ANSWERS.merge(tried:, reason: "Edited."))), written)
  end

  def test_the_template_says_which_character_marks_its_comment_lines_when_a_hash_starts_a_line_of_the_old_answer
    write("todo.kdl", Alibi::Formats.one.write(commented(ANSWERS.merge(tried: "# not a comment"))))
    launch = RecordingLaunch.new
    amend(terminal: true, launch:)

    assert_includes(launch.seen.first, "\n; Write the answer above these lines. Lines that start with ; are dropped.\n")
    assert_includes(launch.seen.last, "\n# Write the answer above these lines. Lines that start with # are dropped.\n")
  end

  def test_asks_in_the_order_of_the_questions
    launch = RecordingLaunch.new
    amend(terminal: true, launch:)

    assert_equal(%w[tried evidence unfixable reason], launch.started.map { |words| File.basename(words.last, ".txt") })
  end

  def test_the_template_has_the_alibi_and_the_question_as_comment_lines_under_the_old_answer
    launch = RecordingLaunch.new
    amend(terminal: true, launch:)

    assert_includes(
      launch.seen.last,
      "#{ANSWERS[:reason]}\n# alibi #{total_id} lib/a.rb\n#\n# Why is the match necessary at its place?\n"
    )
  end

  def test_what_the_editor_leaves_is_the_new_answer
    launch = RecordingLaunch.new { |path| File.write(path, "Edited.\n") if File.basename(path) == "reason.txt" }

    assert_equal(0, amend(terminal: true, launch:))
    assert_equal(Alibi::Formats.one.write(amended(reason: "Edited.")), written)
  end

  def test_an_editor_that_leaves_the_old_answer_is_no_change_for_that_question
    launch = RecordingLaunch.new { |path| File.write(path, "Edited.\n") if File.basename(path) == "tried.txt" }
    amend(terminal: true, launch:)

    assert_equal(
      "amended the alibi #{total_id} in todo.kdl, changing tried; to check it, run alibi todo.kdl\n", @out.string
    )
  end

  def test_an_editor_left_as_it_was_for_every_question_changes_nothing_and_is_refused
    before = written

    assert_equal(2, amend(terminal: true, launch: RecordingLaunch.new))
    assert_includes(@err.string, "no answer of the alibi #{total_id} changed, so nothing was written")
    assert_equal(before, written)
  end

  def test_no_input_opens_no_editor_and_keeps_each_answer_that_no_flag_gives
    launch = RecordingLaunch.new
    amend(*new_answer_flags(NEW_ANSWERS.slice(:reason)), "--no-input", terminal: true, launch:)

    assert_empty(launch.started)
    assert_equal(Alibi::Formats.one.write(amended(reason: NEW_ANSWERS[:reason])), written)
  end

  def test_an_editor_that_leaves_nothing_stops_writing_nothing_and_says_how_to_keep_the_alibi_or_take_it_out
    launch = RecordingLaunch.new { |path| File.write(path, "") if File.basename(path) == "evidence.txt" }
    before = written

    assert_equal(2, amend(terminal: true, launch:))
    assert_equal(
      "alibi: nothing was written, since `evidence` has no answer: run alibi amend todo.kdl #{total_id} again with " \
        "an answer, or take the alibi out with alibi remove todo.kdl #{total_id}\n",
      @err.string
    )
    assert_equal(before, written)
  end

  # The alibi file with the alibi for the first match, and the others, as they are, with +answers+ in the first.
  private def commented(answers)
    alibi_file(alibi(SNIPPET, answers:), *alibis.drop(1))
  end

  private def amend(*, terminal:, launch:)
    run_with("amend", "todo.kdl", total_id, *, terminal:, launch:)
  end
end
