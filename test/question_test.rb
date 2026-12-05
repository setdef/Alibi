# frozen_string_literal: true

require "test_helper"

class QuestionTest < Minitest::Test
  QUESTION = Alibi::Question.new("reason", "Why is the match necessary here?\nSay what a reader needs to know.")
  private_constant(:QUESTION)

  def test_its_name_is_its_to_s
    assert_equal("reason", QUESTION.to_s)
  end

  def test_its_flag_is_its_name_and_file
    assert_equal("--reason-file", QUESTION.flag)
  end

  def test_its_template_is_made_of_its_text
    template = QUESTION.template

    assert_kind_of(Alibi::Template, template)
    assert_includes(template.to_s, "# Why is the match necessary here?\n# Say what a reader needs to know.\n")
  end

  def test_its_stop_says_nothing_was_written_and_to_fix_the_code_instead
    error = QUESTION.stopped

    assert_kind_of(Alibi::Stopped, error)
    assert_equal("nothing was written, since `reason` has no answer: fix the code instead", error.message)
  end

  def test_its_stop_gives_the_words_that_the_command_asked_for_instead_of_fix_the_code
    question = Alibi::Question.new("about", "What does this ban?", instead: "run alibi init again, and answer it")

    assert_equal(
      "nothing was written, since `about` has no answer: run alibi init again, and answer it",
      question.stopped.message
    )
  end

  def test_its_missing_answer_gives_each_remedy_before_the_flag
    error = QUESTION.missing("no editor is set", "set VISUAL", "set EDITOR")

    instead = "set VISUAL, or set EDITOR, or pass --reason-file PATH, with - for standard input"

    assert_equal("`reason` has no answer, since no editor is set: #{instead}", error.message)
  end

  def test_its_missing_answer_names_the_flag_and_what_it_takes
    error = QUESTION.missing("there is no terminal")

    assert_kind_of(Alibi::Error, error)
    refute_kind_of(Alibi::Stopped, error)
    assert_equal(
      "`reason` has no answer, since there is no terminal: pass --reason-file PATH, with - for standard input",
      error.message
    )
  end
end
