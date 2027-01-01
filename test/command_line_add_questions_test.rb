# frozen_string_literal: true

require "add_fixtures"

module Alibi
  class CommandLineAddQuestionsTest < Minitest::Test
    include AddFixtures

    FIX = "fix the code so that lib/a.rb:1 no longer matches, and run alibi todo.kdl to check it"
    STOP = "to stop instead, and write nothing: #{FIX}".freeze
    FIRST = [
      "alibi: alibi add asks 4 questions before it writes an alibi for lib/a.rb:1, one at a time. Question 1 of 4, " \
        "`tried`, has no answer yet, since standard input isn't a terminal:",
      "alibi:   What did you try, to fix the code so that it no longer matches?",
      "alibi:   Name each change you made, and what went wrong with it.",
      "alibi:   If you haven't tried one, stop here and try one first.",
      "alibi: to answer it, write the answer in a file and run alibi add todo.kdl lib/a.rb:1 --tried-file PATH, with " \
        "- for standard input",
      "alibi: #{STOP}",
    ].freeze
    private_constant(:FIX, :STOP, :FIRST)

    def test_with_no_answer_and_no_terminal_shows_the_first_question_alone_and_writes_nothing
      before = written

      assert_equal(2, run_with("add", "todo.kdl", "lib/a.rb:1"))
      assert_equal(FIRST, @err.string.lines(chomp: true))
      assert_equal([before, ""], [written, @out.string])
    end

    def test_with_the_first_answer_shows_the_second_question_and_the_command_line_that_has_the_first
      run_with("add", "todo.kdl", "lib/a.rb:1", *answer_flags(ANSWERS.slice(:tried)))
      lines = @err.string.lines(chomp: true)

      assert_match(/Question 2 of 4, `evidence`, has no answer yet/, lines.first)
      assert_includes(lines, "alibi:   What shows that the match is necessary at its place?")
      assert_includes(
        lines,
        "alibi: to answer it, write the answer in a file and run alibi add todo.kdl lib/a.rb:1 --tried-file " \
          "tried.txt --evidence-file PATH, with - for standard input"
      )
    end

    def test_with_two_answers_shows_the_third_question
      run_with("add", "todo.kdl", "lib/a.rb:1", *answer_flags(ANSWERS.slice(:tried, :evidence)))

      assert_includes(@err.string, "Question 3 of 4, `unfixable`")
      assert_includes(@err.string, "alibi:   Why can no change to the code remove the match?\n")
    end

    def test_with_three_answers_shows_the_fourth_question
      run_with("add", "todo.kdl", "lib/a.rb:1", *answer_flags(ANSWERS.except(:reason)))

      assert_includes(@err.string, "Question 4 of 4, `reason`")
      assert_includes(@err.string, "alibi:   Why is the match necessary at its place?\n")
    end

    def test_the_command_line_of_the_next_question_asks_again_for_an_answer_that_came_from_standard_input
      run_with("add", "todo.kdl", "lib/a.rb:1", "--tried-file", "-", stdin: "Tried.\n")

      assert_includes(
        @err.string.lines(chomp: true),
        "alibi: to answer it, write the answer in a file and run alibi add todo.kdl lib/a.rb:1 --tried-file PATH " \
          "--evidence-file PATH, with - for standard input"
      )
    end

    def test_the_command_line_of_the_next_question_writes_the_alibi_file_and_the_match_address_for_a_shell
      @projects = MemoryProject.new(["lib/a b.rb", CODE])
      write("my todo.kdl", written)
      run_with("add", "my todo.kdl", "lib/a b.rb:1", *answer_flags(ANSWERS.slice(:tried)))
      file = FileWord.new("my todo.kdl")
      address = ShellWord.new("lib/a b.rb:1")

      assert_includes(
        @err.string.lines(chomp: true),
        "alibi: to answer it, write the answer in a file and run alibi add #{file} #{address} --tried-file tried.txt " \
          "--evidence-file PATH, with - for standard input"
      )
    end

    def test_with_no_input_shows_the_question_too
      assert_equal(2, run_with("add", "todo.kdl", "lib/a.rb:1", "--no-input", terminal: true))
      assert_includes(@err.string, "Question 1 of 4, `tried`, has no answer yet, since --no-input was passed:")
    end

    def test_an_empty_answer_stops_writing_nothing_and_says_to_fix_the_code
      ANSWERS.each_key do |question|
        before = written
        @err.truncate(0)
        @err.rewind

        assert_equal(2, add("lib/a.rb:1", ANSWERS.merge(question => " ")), question)
        assert_equal("alibi: nothing was written, since `#{question}` has no answer: #{FIX}\n", @err.string)
        assert_equal(before, written)
      end
    end

    def test_an_editor_left_as_it_was_stops_writing_nothing
      assert_equal(2, run_with("add", "todo.kdl", "lib/a.rb:1", terminal: true))
      assert_match(/\Aalibi: nothing was written, since `tried` has no answer: fix the code so that/, @err.string)
    end

    def test_each_question_in_the_editor_has_its_text_and_how_to_stop
      texts = ANSWERS.values
      launch = RecordingLaunch.new { |path| File.write(path, "#{texts.shift}\n#{File.read(path)}") }
      run_with("add", "todo.kdl", "lib/a.rb:1", terminal: true, launch:)

      assert_includes(launch.seen.first, "# What did you try, to fix the code so that it no longer matches?\n")
      assert_includes(launch.seen.last, "# Why is the match necessary at its place?\n")
      assert(launch.seen.all? { |text| text.include?("# To stop and write nothing, leave the answer empty.\n") })
    end
  end
end
