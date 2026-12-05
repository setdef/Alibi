# frozen_string_literal: true

require "init_fixtures"

# `alibi init FILE --files=GLOB --pattern=REGEX`, which writes a new alibi file in format 1, sealed, with no alibis.
class CommandLineInitTest < Minitest::Test
  include InitFixtures

  def test_writes_the_alibi_file_in_format_one_sealed_with_the_about_from_a_file_and_no_alibis
    File.write(File.join(@folder, "why.txt"), "#{ABOUT}\r\n\r\n")

    assert_equal(0, run_with("init", "todo.kdl", *FLAGS, "--about-file", "why.txt"))
    assert_equal(WRITTEN, written("todo.kdl"))
  end

  # The form that Alibi's messages and documentation show, which on Windows no wildcard in it can reach.
  def test_takes_the_glob_and_the_pattern_after_an_equals_sign_as_it_takes_them_after_a_space
    flags = ["--files=lib/**/*.rb", "--pattern=TODO", "--about-file", "-"]

    assert_equal(0, run_with("init", "todo.kdl", *flags, stdin: ABOUT))
    assert_equal(WRITTEN, written("todo.kdl"))
  end

  def test_reads_a_relative_file_of_answers_from_its_folder_when_it_is_given_no_asking
    File.write(File.join(@folder, "why.txt"), "#{ABOUT}\n")
    command_line = Alibi::CommandLine.new(out: @out, err: @err, folder: @folder, projects: @projects)

    assert_equal(0, command_line.run(["init", "todo.kdl", *FLAGS, "--about-file", "why.txt"]))
    assert_equal(WRITTEN, written("todo.kdl"))
  end

  def test_takes_the_about_from_standard_input_for_a_dash
    assert_equal(0, init("todo.kdl"))
    assert_equal(WRITTEN, written("todo.kdl"))
    assert_empty(@err.string)
  end

  def test_takes_the_about_in_the_editor_when_standard_input_is_a_terminal
    launch = RecordingLaunch.new { |path| File.write(path, "#{ABOUT}\n") }

    assert_equal(0, run_with("init", "todo.kdl", *FLAGS, terminal: true, launch:))
    assert_equal(WRITTEN, written("todo.kdl"))
  end

  def test_asks_in_the_editor_what_the_alibi_file_bans_and_why
    launch = RecordingLaunch.new { |path| File.write(path, "#{ABOUT}\n") }
    run_with("init", "todo.kdl", *FLAGS, terminal: true, launch:)

    assert_includes(launch.seen.first, "What does this alibi file ban, and why does the project ban it?")
  end

  def test_creates_the_folders_above_the_alibi_file
    assert_equal(0, init(".config/alibi/todo.kdl"))
    assert_equal(WRITTEN, written(File.join(".config", "alibi", "todo.kdl")))
  end

  def test_says_which_alibi_file_it_wrote_and_the_command_that_checks_it
    init(".config/alibi/todo.kdl")

    assert_equal("wrote .config/alibi/todo.kdl; to check it, run alibi .config/alibi/todo.kdl\n", @out.string)
    assert_empty(@err.string)
  end

  def test_writes_the_command_that_checks_it_with_the_name_as_a_shell_of_the_system_reads_it
    ["my file.kdl", "-x.kdl"].each { |name| init_after_separator(name) }
    words = ["my file.kdl", "-x.kdl"].map { |name| Alibi::FileWord.new(name) }

    assert_equal(
      "wrote my file.kdl; to check it, run alibi #{words.first}\nwrote -x.kdl; to check it, run alibi #{words.last}\n",
      @out.string
    )
  end

  def test_writes_the_name_of_the_alibi_file_with_a_character_that_reorders_text_as_an_escape
    init_after_separator("a\u202E.kdl")

    assert_includes(@out.string, "wrote a\\xE2\\x80\\xAE.kdl; ")
  end

  def test_the_alibi_file_it_wrote_is_one_that_a_check_reads_and_that_fails_on_its_matches
    init("todo.kdl")
    @out.truncate(0)
    @out.rewind

    assert_equal(1, run_with("todo.kdl"))
    assert_equal(
      "todo.kdl: failed: 1 match in 2 files: fix the code, or run alibi add todo.kdl PATH:LINE for each match with " \
        "no alibi\n" \
        "lib/b.rb:1: x # TODO\n",
      @out.string
    )
  end

  def test_looks_for_the_project_from_the_folder_the_alibi_file_goes_in_or_the_nearest_one_that_exists
    init("a/b/todo.kdl")
    FileUtils.mkdir_p(File.join(@folder, "c"))
    init("c/todo.kdl")

    assert_equal([@folder, File.join(@folder, "c")], @projects.folders)
  end

  def test_a_name_that_starts_with_a_tilde_is_a_file_of_that_name_as_for_a_check
    assert_equal(0, init("~x.kdl"))
    assert_equal(WRITTEN, written("~x.kdl"))
  end

  def test_help_for_init_is_printed_with_nothing_written
    assert_equal(0, run_with("init", "--help"))
    assert_includes(@out.string, "Usage: alibi init")
    assert_empty(Dir.children(@folder))
  end

  def test_help_beside_a_flag_given_twice_is_the_help_of_init_since_help_added_to_the_end_of_anything_is_help
    assert_equal(0, run_with("init", "--help", "--files", "a", "--files", "b"))
    assert_includes(@out.string, "Usage: alibi init")
    assert_equal(["", []], [@err.string, Dir.children(@folder)])
  end
end
