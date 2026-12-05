# frozen_string_literal: true

require "init_fixtures"

# What `alibi init` refuses, each with nothing written: a file that exists, a command line it can't use, what a check
# would refuse in a glob or a pattern, and an about that has no text.
class CommandLineInitRefusalsTest < Minitest::Test
  include InitFixtures

  EXISTS = "alibi: todo.kdl exists already: Alibi doesn't replace it, so name another file, or delete this one\n"
  NOT_UTF8 = "alibi: the answer in standard input isn't UTF-8 text\n"
  private_constant(:EXISTS, :NOT_UTF8)

  def test_an_alibi_file_that_exists_is_an_error_and_is_left_as_it_is
    File.write(File.join(@folder, "todo.kdl"), "mine\n")

    assert_equal(2, init("todo.kdl"))
    assert_equal(EXISTS, @err.string)
    assert_equal(["todo.kdl"], Dir.children(@folder))
  end

  def test_an_alibi_file_that_exists_is_refused_before_anyone_is_asked_for_the_about
    File.write(File.join(@folder, "todo.kdl"), "mine\n")
    launch = RecordingLaunch.new

    assert_equal(2, run_with("init", "todo.kdl", *FLAGS, terminal: true, launch:))
    assert_empty(launch.started)
  end

  def test_with_no_terminal_and_no_about_file_is_an_error_that_names_the_flag
    assert_equal(2, run_with("init", "todo.kdl", *FLAGS))
    assert_equal(
      "alibi: `about` has no answer, since standard input isn't a terminal: pass --about-file PATH, " \
        "with - for standard input\n",
      @err.string
    )
    assert_empty(Dir.children(@folder))
  end

  def test_with_no_input_and_a_terminal_is_an_error_that_says_so
    launch = RecordingLaunch.new { |path| File.write(path, "#{ABOUT}\n") }

    assert_equal(2, run_with("init", "todo.kdl", *FLAGS, "--no-input", terminal: true, launch:))
    assert_includes(@err.string, "--no-input was passed")
    assert_empty(launch.started)
  end

  def test_a_bare_init_prints_the_help_page_of_init_on_standard_error_with_no_fault_and_no_hint
    page = StringIO.new
    Alibi::CommandLine.new(out: page, err: StringIO.new, folder: @folder).run(["init", "--help"])

    assert_equal(2, run_with("init"))
    assert_equal(page.string, @err.string)
  end

  def test_a_bare_init_writes_nothing_on_standard_output_and_no_file
    run_with("init")

    assert_empty(@out.string)
    assert_empty(Dir.children(@folder))
  end

  def test_an_init_with_a_flag_and_no_alibi_file_keeps_its_faults_and_its_hint_and_no_help_page
    assert_equal(2, run_with("init", "--no-input"))
    lines = @err.string.lines

    assert_equal([4, "alibi: run alibi init --help to see how to use alibi init\n"], [lines.size, lines.last])
    refute_includes(@err.string, "Usage:")
  end

  def test_a_flag_given_twice_is_an_error_that_names_it_and_ends_with_the_hint_and_writes_nothing
    assert_equal(2, run_with("init", "todo.kdl", *FLAGS, "--files", "test/**/*.rb", "--about-file", "-", stdin: ABOUT))
    assert_equal(
      "alibi: Variadic flag --files accepts at most 1 value(s), got 2\n" \
        "alibi: run alibi init --help to see how to use alibi init\n",
      @err.string
    )
    assert_empty(Dir.children(@folder))
  end

  def test_an_about_with_nothing_in_it_stops_the_command
    assert_equal(2, init("todo.kdl", about: " \n\n"))
    assert_equal(
      "alibi: nothing was written, since `about` has no answer: run alibi init again, and say what the alibi file " \
        "bans and why\n",
      @err.string
    )
    assert_empty(Dir.children(@folder))
  end

  def test_an_about_that_a_file_cannot_give_is_an_error_that_names_the_file
    assert_equal(2, run_with("init", "todo.kdl", *FLAGS, "--about-file", "nowhere.txt"))
    assert_equal("alibi: can't read nowhere.txt for `about`: no such file or directory\n", @err.string)
    assert_empty(Dir.children(@folder))
  end

  def test_an_about_that_is_not_utf_8_is_an_error_that_says_where_it_came_from
    assert_equal(2, init("todo.kdl", about: "bad \xFF\n"))
    assert_equal(NOT_UTF8, @err.string)
    assert_empty(Dir.children(@folder))
  end

  def test_a_missing_flag_is_an_error_that_names_it_with_the_hint
    assert_equal(2, run_with("init", "todo.kdl", "--files", "lib/**/*.rb"))
    assert_equal(
      "alibi: --pattern is missing: write the regular expression that finds what it bans, as --pattern REGEX, " \
        "or start from an example with --example NAME\n" \
        "alibi: run alibi init --help to see how to use alibi init\n",
      @err.string
    )
    assert_empty(Dir.children(@folder))
  end

  def test_both_flags_missing_is_a_line_for_each
    assert_equal(2, run_with("init", "todo.kdl"))
    assert_match(
      /\Aalibi: --files is missing: .*\nalibi: --pattern is missing: .*\nalibi: run alibi init --help /,
      @err.string
    )
  end

  def test_ctrl_c_while_asking_is_the_interruption_and_writes_nothing
    launch = Object.new
    launch.define_singleton_method(:run) { |_program, _arguments| raise(Interrupt) }

    assert_equal(130, run_with("init", "todo.kdl", *FLAGS, terminal: true, launch:))
    assert_equal("alibi: interrupted\n", @err.string)
    assert_empty(Dir.children(@folder))
  end
end
