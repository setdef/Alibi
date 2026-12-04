# frozen_string_literal: true

require "test_helper"

class OptionReadingTest < Minitest::Test
  def test_no_arguments_give_a_command_line_with_nothing_in_it
    parsed = read

    refute_predicate(parsed, :list?)
    refute(parsed.flag?("help"))
    assert_empty(parsed.alibi_files)
  end

  def test_each_option_is_a_flag
    parsed = read("--help", "--version")

    assert(parsed.flag?("help"))
    assert(parsed.flag?("version"))
  end

  def test_an_abbreviated_option_is_an_error
    error = assert_raises(Alibi::UsageError) { read("--vers") }

    assert_equal("invalid option: --vers", error.message)
  end

  def test_an_unknown_option_is_an_error
    error = assert_raises(Alibi::UsageError) { read("--bogus") }

    assert_equal("invalid option: --bogus", error.message)
  end

  def test_the_words_before_a_double_dash_are_apart_from_the_words_after_it
    parsed = read("a.kdl", "--", "unsafe", "--version", "--")

    refute(parsed.flag?("version"))
    assert_equal(["a.kdl"], parsed.unseparated_files)
    assert_equal(["a.kdl", "unsafe", "--version", "--"], parsed.alibi_files)
  end

  def test_list_as_the_first_argument_is_the_command_and_the_words_after_it_are_files
    parsed = read("list", "a.kdl", "dir/b.kdl")

    assert_predicate(parsed, :list?)
    assert_equal(["a.kdl", "dir/b.kdl"], parsed.alibi_files)
  end

  def test_list_anywhere_else_is_a_word_before_the_separator
    assert_equal(["a.kdl", "list"], read("a.kdl", "list").unseparated_files)
    assert_equal(["list"], read("--version", "list").unseparated_files)
    assert_equal(["list"], read("list", "list").unseparated_files)
  end

  def test_list_after_a_double_dash_is_an_alibi_file_and_no_command
    parsed = read("--", "list")

    refute_predicate(parsed, :list?)
    assert_equal(["list"], parsed.alibi_files)
  end

  private def read(*arguments)
    Alibi::OptionReading.new(arguments).read
  end
end
