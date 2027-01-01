# frozen_string_literal: true

require "test_helper"

module Alibi
  class QuestionTest < Minitest::Test
    QUESTION = Question.new("reason", "Why is the match necessary here?\nSay what a reader needs to know.")
    NEXT = [
      "Question 1, `tried`, has no answer yet, since standard input isn't a terminal:",
      "  What did you try?",
      "  Name each change.",
      "to answer it, write the answer in a file and run alibi add a.kdl b.rb:2 --tried-file PATH, " \
        "with - for standard input",
      "to stop instead, and write nothing: fix the code",
    ].freeze
    private_constant(:QUESTION, :NEXT)

    def test_its_name_is_its_to_s
      assert_equal("reason", QUESTION.to_s)
    end

    def test_its_flag_is_its_name_and_file
      assert_equal("--reason-file", QUESTION.flag)
    end

    def test_its_template_is_made_of_its_text
      template = QUESTION.template

      assert_kind_of(Template, template)
      assert_includes(template.to_s, "# Why is the match necessary here?\n# Say what a reader needs to know.\n")
    end

    def test_its_template_starts_with_the_answer_it_was_given_to_start_from
      question = Question.new("reason", "Why?", answer: "Because.\nTwice.")

      assert_operator(question.template.to_s, :start_with?, "Because.\nTwice.\n# Why?\n")
    end

    def test_its_template_shows_the_subject_it_was_given_as_a_comment_line_above_its_text
      question = Question.new("reason", "Why?", subject: "lib/a.rb:2: x # TODO")

      assert_includes(question.template.to_s, "\n# lib/a.rb:2: x # TODO\n#\n# Why?\n")
    end

    def test_its_template_has_no_subject_when_it_was_given_none
      refute_includes(QUESTION.template.to_s, "lib/a.rb")
      assert_equal(Template.new("Why?").to_s, Question.new("reason", "Why?").template.to_s)
    end

    def test_its_template_is_refused_for_an_old_answer_that_leaves_no_comment_character_saying_how_to_answer_in_a_file
      answer = "# line\n; line\n@ line\n! line\n$ line\n% line\n^ line\n& line\n| line\n: line"
      error = assert_raises(Error) { Question.new("reason", "Why?", answer:).template }

      assert_equal(
        "a line of the text that the editor's file starts with starts with each of # ; @ ! $ % ^ & | :, so no " \
          "character is left to mark a comment line: give the answer to `reason` in a file, with --reason-file PATH, " \
          "or - for standard input",
        error.message
      )
    end

    def test_its_stop_says_nothing_was_written_and_to_fix_the_code_instead
      error = QUESTION.stopped

      assert_instance_of(StoppedAtQuestion, error)
      assert_equal("nothing was written, since `reason` has no answer: fix the code instead", error.message)
    end

    def test_its_stop_gives_the_words_that_the_command_asked_for_instead_of_fix_the_code
      question = Question.new("about", "What does this ban?", instead: "run alibi init again, and answer it")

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

    def test_its_missing_answer_is_unanswered_and_says_so_in_one_line
      error = QUESTION.missing("there is no terminal")

      assert_kind_of(Unanswered, error)
      assert_equal([error.message], error.faults)
    end

    def test_its_missing_answer_shows_it_as_the_next_question_with_its_text_how_to_answer_and_how_to_stop
      question = Question.new("tried", "What did you try?\nName each change.", instead: "fix the code")
      lines = question.missing("standard input isn't a terminal").next_question("Question 1", "alibi add a.kdl b.rb:2")

      assert_equal(NEXT, lines.faults)
      assert_kind_of(Error, lines)
    end

    def test_shows_its_text_indented_with_a_blank_line_left_empty
      assert_equal(["  First.", "", "  Second."], Question.new("a", "First.\n\nSecond.").shown)
    end

    def test_its_next_question_gives_each_remedy_before_the_command_line
      question = Question.new("tried", "What did you try?", instead: "fix the code")
      lines = question.missing("no editor is set", "set VISUAL").next_question("Question 1", "alibi add a.kdl b.rb:2")

      assert_equal(
        "to answer it, set VISUAL, or write the answer in a file and run alibi add a.kdl b.rb:2 --tried-file PATH, " \
          "with - for standard input",
        lines.faults[-2]
      )
    end

    def test_its_missing_answer_names_the_flag_and_what_it_takes
      error = QUESTION.missing("there is no terminal")

      assert_kind_of(Error, error)
      refute_kind_of(Stopped, error)
      assert_equal(
        "`reason` has no answer, since there is no terminal: pass --reason-file PATH, with - for standard input",
        error.message
      )
    end
  end
end
