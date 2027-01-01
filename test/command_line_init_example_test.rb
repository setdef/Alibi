# frozen_string_literal: true

require "init_fixtures"

# `alibi init FILE --example NAME`, which starts from one of the examples that come with Alibi: its glob, its pattern,
# and an about taken from its opening comment.
class CommandLineInitExampleTest < Minitest::Test
  include InitFixtures

  EXAMPLES = File.expand_path("../examples/alibi", __dir__)
  NAME = "ts-ignore-never"
  private_constant(:EXAMPLES, :NAME)

  def test_writes_the_alibi_file_with_the_glob_the_pattern_and_the_about_of_the_example
    assert_equal(0, run_with("init", "ts.kdl", "--example", NAME, "--files", "**/*"))
    assert_equal(expected(glob: "**/*"), written("ts.kdl"))
    assert_empty(@err.string)
  end

  def test_keeps_the_glob_of_the_example_when_no_glob_is_given
    @projects = MemoryProject.new(["src/a.ts", "x\n"])

    assert_equal(0, run_with("init", "ts.kdl", "--example", NAME))
    assert_equal(expected(glob: example_text[/^files "(.*)"$/, 1]), written("ts.kdl"))
  end

  def test_asks_nobody_for_the_about
    launch = RecordingLaunch.new

    assert_equal(0, run_with("init", "ts.kdl", "--example", NAME, "--files", "**/*", terminal: true, launch:))
    assert_empty(launch.started)
  end

  def test_says_which_alibi_file_it_wrote_and_the_command_that_checks_it
    run_with("init", "ts.kdl", "--example", NAME, "--files", "**/*")

    assert_equal("wrote ts.kdl; to check it, run alibi ts.kdl\n", @out.string)
  end

  def test_the_glob_of_the_example_must_match_a_file_of_the_project_as_any_glob_must
    assert_equal(2, run_with("init", "ts.kdl", "--example", NAME))
    assert_includes(@err.string, "matches no file under the folder")
  end

  def test_the_glob_that_replaces_the_one_of_the_example_must_match_a_file_of_the_project_too
    assert_equal(2, run_with("init", "ts.kdl", "--example", NAME, "--files", "src/*"))
    assert_includes(@err.string, %(the glob "src/*" matches no file under the folder))
  end

  def test_an_example_that_does_not_exist_is_an_error_that_lists_the_names_there_are
    assert_equal(2, run_with("init", "ts.kdl", "--example", "ts"))
    assert_match(
      /\Aalibi: no example is named ts: the examples are cargo-lint-allow-never, .*, and ts-nocheck-never\n\z/,
      @err.string
    )
  end

  def test_an_example_that_does_not_exist_writes_nothing
    run_with("init", "ts.kdl", "--example", "ts")

    assert_empty(Dir.children(@folder))
  end

  def test_an_alibi_file_that_exists_is_refused_before_the_example_is_read
    File.write(File.join(@folder, "ts.kdl"), "mine\n")

    assert_equal(2, run_with("init", "ts.kdl", "--example", "nothing"))
    assert_includes(@err.string, "ts.kdl exists already")
  end

  def test_the_example_flag_conflicts_with_the_pattern_flag_and_the_hint_follows
    assert_equal(2, run_with("init", "ts.kdl", "--example", NAME, "--pattern", "x"))
    assert_equal(
      "alibi: Invalid flag `--example`: conflicts with --pattern\n" \
        "alibi: run alibi init --help to see how to use alibi init\n",
      @err.string
    )
  end

  def test_the_example_flag_conflicts_with_the_about_file_flag
    assert_equal(2, run_with("init", "ts.kdl", "--example", NAME, "--about-file", "-"))
    assert_includes(@err.string, "Invalid flag `--example`: conflicts with --about-file")
  end

  def test_the_example_flag_needs_no_files_and_no_pattern_but_still_an_alibi_file
    assert_equal(2, run_with("init", "--example", NAME))
    assert_match(/\Aalibi: alibi init needs the alibi file to write/, @err.string)
  end

  def test_every_example_that_the_program_carries_makes_an_alibi_file_that_a_check_reads
    Alibi::Examples.new.names.each do |name|
      assert_equal(0, run_with("init", "#{name}.kdl", "--example", name, "--files", "**/*"), name)
      assert_instance_of(Alibi::AlibiFile, Alibi::AlibiFile.parse(written("#{name}.kdl")), name)
    end
  end

  # The alibi file that init writes from the example, worked out from the example's text by a rule of its own: the
  # opening comment lines, without their markers, are the about.
  private def expected(glob:)
    comment = example_text.lines.take_while { |line| line.start_with?("//") }
    markerless = comment.map { |line| line.sub(%r{\A// ?}, "") }
    about = markerless.join.rstrip
    pattern = example_text[/^pattern \#"(.*)"\#$/, 1]
    alibi_file = Alibi::AlibiFile.new(glob: Alibi::Glob.new(glob), pattern: Alibi::Pattern.new(pattern), about:)
    Alibi::Formats.one.write(alibi_file)
  end

  private def example_text
    File.read(File.join(EXAMPLES, "#{NAME}.kdl"))
  end
end
