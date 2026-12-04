# frozen_string_literal: true

require "test_helper"

class RequestTest < Minitest::Test
  USAGE = "Usage: alibi [FILE.kdl ...] [--version] [--help]\n       alibi list [FILE.kdl ...]"
  ALONE = "--version and --help take no command or alibi file"
  BARE = "unsafe isn't an Alibi command: to check a file of that name, write ./unsafe"
  LIST_FIRST = "list is a command only as the first argument: to check a file of that name, write ./list"
  private_constant(:USAGE, :ALONE, :BARE, :LIST_FIRST)

  def test_version_answers_with_the_version
    assert_equal([Alibi::VERSION], request(flags: ["version"]).answers)
  end

  def test_help_answers_with_the_usage
    assert_equal([USAGE], request(flags: ["help"]).answers)
  end

  def test_both_flags_answer_with_the_version_before_the_usage_line_whatever_their_order
    assert_equal([Alibi::VERSION, USAGE], request(flags: %w[help version]).answers)
  end

  def test_alibi_files_have_no_answers
    request = request(files_before_separator: ["a.kdl", "b.kdl"])

    assert_empty(request.answers)
    assert_equal(["a.kdl", "b.kdl"], request.alibi_files { ["conventional.kdl"] })
  end

  def test_with_no_alibi_file_names_the_ones_the_block_gives
    assert_equal(["conventional.kdl"], request.alibi_files { ["conventional.kdl"] })
  end

  def test_an_alibi_file_beside_a_flag_is_an_error
    error = assert_raises(Alibi::UsageError) { request(flags: ["version"], files_before_separator: ["FILE.kdl"]).answers }

    assert_equal(ALONE, error.message)
  end

  def test_an_alibi_file_after_the_separator_beside_a_flag_is_an_error
    error = assert_raises(Alibi::UsageError) { request(flags: ["help"], files_after_separator: ["FILE.kdl"]).answers }

    assert_equal(ALONE, error.message)
  end

  def test_the_command_list_beside_a_flag_is_an_error
    error = assert_raises(Alibi::UsageError) { request(command: "list", flags: ["help"]).answers }

    assert_equal(ALONE, error.message)
  end

  def test_an_argument_with_a_dot_or_a_slash_is_an_alibi_file
    names = ["todos.kdl", "concerns/todos", "./unsafe", ".", "a/b.kdl"]

    assert_equal(names, request(files_before_separator: names).alibi_files { [] })
  end

  def test_a_bare_word_is_an_error_that_says_how_to_name_a_file_of_that_name
    error = assert_raises(Alibi::UsageError) { request(files_before_separator: ["unsafe"]) }

    assert_equal(BARE, error.message)
  end

  def test_a_bare_word_is_an_error_among_alibi_files_before_the_separator
    assert_raises(Alibi::UsageError) { request(files_before_separator: ["a.kdl", "unsafe", "b.kdl"]) }
    assert_raises(Alibi::UsageError) { request(files_before_separator: ["unsafe"], files_after_separator: ["b.kdl"]) }
  end

  def test_every_argument_after_the_separator_is_an_alibi_file
    request = request(files_before_separator: ["a.kdl"], files_after_separator: ["unsafe", "--version", "--"])

    assert_empty(request.answers)
    assert_equal(["a.kdl", "unsafe", "--version", "--"], request.alibi_files { [] })
  end

  def test_the_command_list_is_a_list_and_names_no_alibi_file
    request = request(command: "list")

    assert_predicate(request, :list?)
    assert_empty(request.answers)
    assert_equal([".config/alibi/todos.kdl"], request.alibi_files { [".config/alibi/todos.kdl"] })
  end

  def test_the_alibi_files_after_list_are_the_ones_to_list
    request = request(command: "list", files_before_separator: ["a.kdl", "dir/b.kdl"])

    assert_predicate(request, :list?)
    assert_equal(["a.kdl", "dir/b.kdl"], request.alibi_files { [] })
  end

  def test_every_argument_after_list_and_the_separator_is_an_alibi_file
    request = request(command: "list", files_after_separator: %w[unsafe list])

    assert_equal(%w[unsafe list], request.alibi_files { [] })
  end

  def test_a_request_with_no_command_is_not_a_list
    refute_predicate(request, :list?)
    refute_predicate(request(files_before_separator: ["a.kdl"]), :list?)
  end

  def test_list_after_the_separator_is_an_alibi_file_and_no_command
    request = request(files_after_separator: ["list"])

    refute_predicate(request, :list?)
    assert_equal(["list"], request.alibi_files { [] })
  end

  def test_list_is_a_command_only_as_the_first_argument
    [
      { files_before_separator: ["a.kdl", "list"] },
      { flags: ["version"], files_before_separator: ["list"] },
      { command: "list", files_before_separator: ["list"] },
].each do |words|
      error = assert_raises(Alibi::UsageError) { request(**words) }

      assert_equal(LIST_FIRST, error.message, words.inspect)
    end
  end

  def test_a_bare_word_after_list_is_an_error
    error = assert_raises(Alibi::UsageError) { request(command: "list", files_before_separator: ["unsafe"]) }

    assert_equal(BARE, error.message)
  end

  private def request(**)
    Alibi::Request.new(Alibi::ParsedCommandLine.new(**))
  end
end
