# frozen_string_literal: true

require "fileutils"
require "stringio"
require "test_helper"
require "tmpdir"

module Alibi
  class AnswersTest < Minitest::Test
    REASON = Question.new("reason", "Why is the match necessary here?")
    TRIED = Question.new("tried", "What was tried, to fix the code instead?")
    A = Question.new("a", "A?")
    B = Question.new("b", "B?")
    C = Question.new("c", "C?")
    private_constant(:REASON, :TRIED, :A, :B, :C)

    class Otherwise
      attr_reader :asked

      def initialize(text)
        @text = text
        @asked = []
      end

      def answer(question)
        @asked << question.to_s
        Answer.new(@text, source: "the editor's file")
      end
    end
    private_constant(:Otherwise)

    def setup
      @folder = Dir.mktmpdir("alibi-answers-")
      @otherwise = Otherwise.new("from the editor\n")
    end

    def teardown
      FileUtils.remove_entry(@folder)
    end

    def test_a_file_that_the_flag_names_is_the_answer_with_its_whitespace_normalized
      write("why.txt", "Tried A.\r\n  Then B.  \r\n\r\n")

      assert_equal("Tried A.\n  Then B.", answers({ REASON => "why.txt" }).ask(REASON))
    end

    def test_a_path_is_read_from_the_folder_that_was_given
      write("answers/why.txt", "from a folder\n")

      assert_equal("from a folder", answers({ REASON => "answers/why.txt" }).ask(REASON))
    end

    def test_a_path_that_starts_with_a_tilde_names_a_file_and_not_someones_home_folder
      write("~why.txt", "tilde\n")

      assert_equal("tilde", answers({ REASON => "~why.txt" }).ask(REASON))
    end

    def test_a_file_is_the_answer_as_written_even_when_a_line_starts_with_a_hash
      write("why.txt", "# Heading\ntext\n")

      assert_equal("# Heading\ntext", answers({ REASON => "why.txt" }).ask(REASON))
    end

    def test_a_dash_is_standard_input
      assert_equal("piped in", answers({ REASON => "-" }, stdin: StringIO.new("piped in\r\n")).ask(REASON))
    end

    def test_a_file_named_for_one_question_leaves_another_to_the_editor
      write("why.txt", "a file\n")
      answers = answers({ REASON => "why.txt" })

      assert_equal("a file", answers.ask(REASON))
      assert_equal("from the editor", answers.ask(TRIED))
      assert_equal(["tried"], @otherwise.asked)
    end

    def test_a_question_that_no_flag_names_is_answered_by_the_editor_with_its_whitespace_normalized
      assert_equal("from the editor", answers({}).ask(REASON))
      assert_equal(["reason"], @otherwise.asked)
    end

    def test_a_file_with_nothing_in_it_stops_the_command
      write("why.txt", " \n\n")

      error = assert_raises(Stopped) { answers({ REASON => "why.txt" }).ask(REASON) }

      assert_equal(REASON.stopped.message, error.message)
    end

    def test_standard_input_with_nothing_in_it_stops_the_command
      assert_raises(Stopped) { answers({ REASON => "-" }, stdin: StringIO.new).ask(REASON) }
    end

    def test_an_answer_with_nothing_in_it_from_the_editor_stops_the_command
      error = assert_raises(Stopped) { answers({}, otherwise: Otherwise.new("\n")).ask(REASON) }

      assert_equal(REASON.stopped.message, error.message)
    end

    def test_a_file_that_is_missing_is_an_error_that_says_which_and_why
      error = assert_raises(Error) { answers({ REASON => "missing.txt" }).ask(REASON) }

      assert_equal("can't read missing.txt for `reason`: no such file or directory", error.message)
    end

    def test_a_folder_in_place_of_a_file_is_an_error_that_says_which
      FileUtils.mkdir_p(File.join(@folder, "why.txt"))

      error = assert_raises(Error) { answers({ REASON => "why.txt" }).ask(REASON) }

      assert_match(/\Acan't read why\.txt for `reason`: /, error.message)
    end

    def test_a_file_that_is_not_utf8_is_an_error_that_names_it
      write("why.txt", "bad \xFF")

      error = assert_raises(Error) { answers({ REASON => "why.txt" }).ask(REASON) }

      assert_equal("the answer in why.txt isn't UTF-8 text", error.message)
    end

    def test_standard_input_that_is_not_utf8_is_an_error_that_names_it
      error = assert_raises(Error) { answers({ REASON => "-" }, stdin: StringIO.new("bad \xFF")).ask(REASON) }

      assert_equal("the answer in standard input isn't UTF-8 text", error.message)
    end

    def test_two_answers_from_standard_input_are_an_error_before_anything_is_asked
      error = assert_raises(Error) { answers({ REASON => "-", TRIED => "-" }) }

      assert_equal(
        "only one answer can come from standard input, but each of `reason` and `tried` names `-`",
        error.message
      )
      assert_empty(@otherwise.asked)
    end

    def test_three_answers_from_standard_input_are_listed_in_a_series
      error = assert_raises(Error) { answers({ A => "-", B => "-", C => "-" }) }

      assert_equal(
        "only one answer can come from standard input, but each of `a`, `b`, and `c` names `-`",
        error.message
      )
    end

    def test_one_dash_among_files_is_not_an_error
      write("why.txt", "a file\n")

      assert_equal("a file", answers({ REASON => "why.txt", TRIED => "-" }, stdin: StringIO.new("x")).ask(REASON))
    end

    private def write(path, bytes)
      FileUtils.mkdir_p(File.dirname(File.join(@folder, path)))
      File.binwrite(File.join(@folder, path), bytes)
    end

    private def answers(files, stdin: StringIO.new, otherwise: @otherwise)
      Answers.new(files:, stdin:, folder: @folder, otherwise:)
    end
  end
end
