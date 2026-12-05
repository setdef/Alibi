# frozen_string_literal: true

require "add_walk_fixtures"

# What `alibi add FILE` refuses to walk, with nothing asked and nothing written: a command line with no terminal, and one
# that gives a file of answers, which holds the answers to one match and not to each of many.
class CommandLineAddWalkRefusalsTest < Minitest::Test
  include AddWalkFixtures

  HINT = "alibi: run alibi add --help to see how to use alibi add\n"
  FIRST = "alibi add todo.kdl lib/a.rb:1:20"
  private_constant(:HINT, :FIRST)

  def test_with_no_terminal_it_is_refused_with_status_two
    assert_equal(2, run_with("add", "todo.kdl"))
    assert_empty(@out.string)
  end

  def test_with_no_terminal_it_says_how_many_matches_have_no_alibi_and_the_command_line_for_the_first
    run_with("add", "todo.kdl")

    assert_equal(
      "alibi: alibi add walks each match with no alibi only at a terminal, and standard input isn't a terminal: " \
        "todo.kdl has 3 matches with no alibi, so add them one at a time, starting with the first: #{FIRST}\n",
      @err.string
    )
  end

  def test_with_no_terminal_it_writes_nothing
    before = written
    run_with("add", "todo.kdl")

    assert_equal(before, written)
  end

  def test_after_no_input_it_is_refused_even_at_a_terminal_and_opens_no_editor
    launch = RecordingLaunch.new

    assert_equal(2, walk("--no-input", launch:))
    assert_empty(launch.started)
  end

  def test_after_no_input_it_says_so
    walk("--no-input")

    assert_includes(@err.string, "and --no-input was passed: todo.kdl has 3 matches with no alibi")
  end

  def test_it_counts_one_match_as_one_and_writes_the_command_line_for_a_shell
    write("my todo.kdl", written)
    @projects = MemoryProject.new(["lib/a.rb", "x # TODO\n"])
    run_with("add", "my todo.kdl")

    assert_includes(@err.string, "#{Alibi::FileWord.new('my todo.kdl')} has 1 match with no alibi, so add it: ")
    assert_operator(@err.string, :end_with?, "alibi add #{Alibi::FileWord.new('my todo.kdl')} lib/a.rb:1:5\n")
  end

  def test_it_says_that_no_match_is_without_an_alibi_even_with_no_terminal_and_passes
    write("todo.kdl", written_for(1, 2, 3))

    assert_equal(0, run_with("add", "todo.kdl"))
    assert_includes(@out.string, "no match is without an alibi in todo.kdl")
  end

  def test_a_file_of_answers_is_refused_with_the_hint_even_at_a_terminal
    assert_equal(2, walk("--tried-file", "t.txt", "--reason-file", "r.txt"))
    assert_operator(@err.string, :end_with?, HINT)
  end

  def test_a_file_of_answers_is_refused_naming_each_flag_given_and_what_to_write_instead
    walk("--tried-file", "t.txt", "--reason-file", "r.txt")

    assert_includes(
      @err.string,
      "alibi: --tried-file and --reason-file can't be used with no match, since a file of answers is for one match: " \
        "name the match, as alibi add todo.kdl PATH:LINE, or give no file of answers to walk each match with no alibi\n"
    )
  end

  def test_a_file_of_answers_writes_nothing
    before = written
    walk("--tried-file", "t.txt")

    assert_equal(before, written)
  end
end
