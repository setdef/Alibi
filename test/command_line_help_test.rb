# frozen_string_literal: true

require "memory_project"
require "stringio"
require "test_helper"

# `--help` wins over everything beside it: clig.dev says "you should be able to add `-h` to the end of anything and it
# should show help."
class CommandLineHelpTest < Minitest::Test
  HINT = "alibi: run alibi --help to see how to use Alibi\n"
  private_constant(:HINT)

  def test_help_beside_an_alibi_file_is_the_help_of_the_command
    assert_help_of("list", %w[list todos.kdl --help])
  end

  def test_help_at_the_end_of_each_command_line_is_the_help_of_the_command_whatever_else_is_on_it
    [
      %w[add todos.kdl lib/a.rb:2 --tried-file t.txt --help],
      %w[amend todos.kdl 0a916d4 --help],
      %w[init todos.kdl --files a --files b --help],
      %w[remove todos.kdl 0a916d4 --stale --help],
      %w[list todos.kdl --id --help],
      %w[list a.kdl b.kdl --id 0a916d4 --help],
    ].each { |arguments| assert_help_of(arguments.first, arguments) }
  end

  def test_help_beside_a_fault_is_still_help
    [%w[--bogus --help], %w[todos.kdl -h --help], %w[--help unsafe]].each { |arguments| assert_help_of(nil, arguments) }
    assert_help_of("add", %w[add todos.kdl --tried-file --help])
  end

  def test_help_before_an_alibi_file_and_after_one_is_the_help_of_alibi
    [%w[--help todos.kdl], %w[todos.kdl --help]].each { |arguments| assert_help_of(nil, arguments) }
  end

  def test_help_before_list_is_the_help_of_alibi_since_list_is_a_command_only_as_the_first_argument
    assert_help_of(nil, %w[--help list])
  end

  def test_version_beside_an_alibi_file_and_help_prints_the_version_first
    assert_equal(0, run_with("todos.kdl", "--help", "--version"))
    assert_equal("#{Alibi::VERSION}\n#{Alibi::UsageSpec.new.help}", @out.string)
  end

  def test_version_beside_an_alibi_file_with_no_help_is_still_an_error
    assert_equal(2, run_with("todos.kdl", "--version"))
    assert_equal("alibi: Invalid flag `FILE`: conflicts with --version\n#{HINT}", @err.string)
    assert_empty(@out.string)
  end

  def test_a_word_after_a_separator_is_a_file_and_never_help
    assert_equal(2, run_with("--", "--help"))
    assert_empty(@out.string)
  end

  private def assert_help_of(command, arguments)
    assert_equal(0, run_with(*arguments), arguments.inspect)
    assert_equal(Alibi::UsageSpec.new.help(command), @out.string, arguments.inspect)
    assert_empty(@err.string, arguments.inspect)
  end

  private def run_with(*arguments)
    @out = StringIO.new
    @err = StringIO.new
    Alibi::CommandLine.new(out: @out, err: @err, projects: MemoryProject.new).run(arguments)
  end
end
