# frozen_string_literal: true

require "memory_project"
require "stringio"
require "test_helper"

# What the command line says that isn't an alibi file to check: `--version`, `--help`, and the lines Alibi refuses.
class CommandLineOptionsTest < Minitest::Test
  HINT = "alibi: run alibi --help to see how to use Alibi\n"
  LIST_HINT = "alibi: run alibi list --help to see how to use alibi list\n"
  private_constant(:HINT, :LIST_HINT)

  def setup
    @out = StringIO.new
    @err = StringIO.new
  end

  def test_version_prints_the_version_and_passes
    assert_equal(0, run_with("--version"))
    assert_equal("#{Alibi::VERSION}\n", @out.string)
    assert_empty(@err.string)
  end

  def test_help_prints_the_help_that_the_usage_spec_renders_and_passes
    assert_equal(0, run_with("--help"))
    assert_equal(Alibi::UsageSpec.new.help, @out.string)
    assert_empty(@err.string)
  end

  def test_help_and_version_print_the_version_before_the_help
    assert_equal(0, run_with("--help", "--version"))
    assert_equal("#{Alibi::VERSION}\n#{Alibi::UsageSpec.new.help}", @out.string)
  end

  def test_help_after_list_prints_the_help_of_list_and_passes
    assert_equal(0, run_with("list", "--help"))
    assert_equal(Alibi::UsageSpec.new.help("list"), @out.string)
    assert_empty(@err.string)
  end

  def test_help_after_list_beside_an_alibi_file_is_an_error_with_one_line_for_its_fault_and_one_that_says_what_to_run
    assert_equal(2, run_with("list", "todos.kdl", "--help"))
    assert_equal("alibi: Invalid flag `FILE`: conflicts with --help\n#{LIST_HINT}", @err.string)
    assert_empty(@out.string)
  end

  def test_version_after_list_is_an_error_that_says_to_run_the_help_of_list
    assert_equal(2, run_with("list", "--version"))
    assert_equal("alibi: Invalid flag `--version`: no such flag\n#{LIST_HINT}", @err.string)
    assert_empty(@out.string)
  end

  def test_an_unknown_option_is_an_error_that_says_to_run_the_help_of_alibi
    assert_equal(2, run_with("--bogus"))
    assert_equal("alibi: Invalid flag `--bogus`: no such flag\n#{HINT}", @err.string)
    assert_empty(@out.string)
  end

  def test_an_error_message_shows_a_control_character_from_the_command_line_as_an_escape
    assert_equal(2, run_with("--\e[2Jx"))
    assert_equal("alibi: Invalid flag `--\\x1B[2Jx`: no such flag\n#{HINT}", @err.string)
  end

  def test_an_option_beside_an_alibi_file_is_an_error_with_one_line_for_its_fault
    assert_equal(2, run_with("--help", "todos.kdl"))
    assert_equal("alibi: Invalid flag `FILE`: conflicts with --help\n#{HINT}", @err.string)
    assert_empty(@out.string)
  end

  def test_each_of_several_faults_of_usage_is_a_line_of_its_own_and_the_line_that_says_what_to_run_comes_once_last
    assert_equal(2, run_with("todos.kdl", "--help", "--version"))
    assert_equal(
      "alibi: Invalid flag `FILE`: conflicts with --version\n" \
        "alibi: Invalid flag `FILE`: conflicts with --help\n#{HINT}",
      @err.string
    )
  end

  def test_a_fault_that_quotes_a_line_break_of_the_command_line_is_one_line_with_the_break_shown_as_an_escape
    assert_equal(2, run_with("--a\nb"))
    assert_equal("alibi: Invalid flag `--a\\x0Ab`: no such flag\n#{HINT}", @err.string)
  end

  def test_list_after_an_option_is_an_error_that_says_it_is_a_command_only_as_the_first_argument
    assert_equal(2, run_with("--help", "list"))
    assert_equal(
      "alibi: list is a command only as the first argument: to check a file of that name, write ./list\n#{HINT}",
      @err.string
    )
    assert_empty(@out.string)
  end

  def test_a_word_that_is_no_command_is_an_error_that_says_to_run_the_help_of_alibi
    assert_equal(2, run_with("unsafe"))
    assert_equal(
      "alibi: unsafe isn't an Alibi command: to check a file of that name, write ./unsafe\n#{HINT}",
      @err.string
    )
  end

  private def run_with(*arguments)
    Alibi::CommandLine.new(out: @out, err: @err, projects: MemoryProject.new).run(arguments)
  end
end
