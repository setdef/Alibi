# frozen_string_literal: true

require "test_helper"

# How the usage spec reads the command `list`, which is a command only as the first argument.
class UsageSpecListTest < Minitest::Test
  SPEC = Alibi::UsageSpec.new
  private_constant(:SPEC)

  def test_list_alone_is_the_command_with_no_alibi_file
    assert_predicate(read("list"), :list?)
    assert_empty(read("list").alibi_files)
  end

  def test_list_as_the_first_argument_is_the_command
    parsed = read("list", "a.kdl", "--", "unsafe")

    assert_predicate(parsed, :list?)
    assert_equal(["a.kdl", "unsafe"], parsed.alibi_files)
    assert_equal(["a.kdl"], parsed.unseparated_files)
  end

  def test_list_after_a_flag_is_a_word_for_a_request_to_refuse
    parsed = read("--help", "list")

    refute_predicate(parsed, :list?)
    assert(parsed.flag?("help"))
    assert_equal(["list"], parsed.unseparated_files)
  end

  def test_list_after_an_alibi_file_is_a_word_for_a_request_to_refuse
    assert_equal(%w[a.kdl list], read("a.kdl", "list").unseparated_files)
  end

  def test_list_after_list_is_a_word_for_a_request_to_refuse
    assert_equal(["list"], read("list", "list").unseparated_files)
  end

  def test_list_after_a_separator_is_an_alibi_file_and_no_command
    parsed = read("--", "list")

    refute_predicate(parsed, :list?)
    assert_equal(["list"], parsed.alibi_files)
  end

  def test_the_help_flag_after_list_is_the_help_of_the_command
    parsed = read("list", "--help")

    assert_predicate(parsed, :list?)
    assert(parsed.flag?("help"))
    assert_empty(parsed.alibi_files)
  end

  def test_the_help_flag_after_list_beside_an_alibi_file_is_an_error_with_one_fault
    [["list", "a.kdl", "--help"], ["list", "--help", "a.kdl"]].each do |arguments|
      error = assert_raises(Alibi::UsageError) { read(*arguments) }

      assert_equal(["Invalid flag `FILE`: conflicts with --help"], error.faults, arguments.inspect)
    end
  end

  def test_the_version_flag_after_list_is_an_error
    error = assert_raises(Alibi::UsageError) { read("list", "--version") }

    assert_equal("Invalid flag `--version`: no such flag", error.message)
  end

  def test_the_short_help_flag_after_list_is_an_error
    assert_raises(Alibi::UsageError) { read("list", "-h") }
  end

  private def read(*arguments)
    SPEC.read(arguments)
  end
end
