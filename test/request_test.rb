# frozen_string_literal: true

require "test_helper"

class RequestTest < Minitest::Test
  USAGE = "Usage: alibi [FILE.kdl ...] [--version] [--help]\n       alibi list [FILE.kdl ...]"
  private_constant(:USAGE)

  def test_version_answers_with_the_version
    assert_equal([Alibi::VERSION], Alibi::Request.new(["--version"]).answers)
  end

  def test_help_answers_with_the_usage
    assert_equal([USAGE], Alibi::Request.new(["--help"]).answers)
  end

  def test_both_options_answer_with_the_version_before_the_usage_line_whatever_their_order
    assert_equal([Alibi::VERSION, USAGE], Alibi::Request.new(["--help", "--version"]).answers)
  end

  def test_alibi_files_have_no_answers
    request = Alibi::Request.new(["a.kdl", "b.kdl"])

    assert_empty(request.answers)
    assert_equal(["a.kdl", "b.kdl"], request.alibi_files { ["conventional.kdl"] })
  end

  def test_with_no_alibi_file_names_the_ones_the_block_gives
    assert_equal(["conventional.kdl"], Alibi::Request.new([]).alibi_files { ["conventional.kdl"] })
  end

  def test_an_alibi_file_beside_an_option_is_an_error
    error = assert_raises(Alibi::UsageError) { Alibi::Request.new(["--version", "FILE.kdl"]).answers }

    assert_equal("--version and --help take no command or alibi file", error.message)
  end

  def test_an_abbreviated_option_is_an_error
    error = assert_raises(Alibi::UsageError) { Alibi::Request.new(["--vers"]) }

    assert_equal("invalid option: --vers", error.message)
  end

  def test_an_argument_with_a_dot_or_a_slash_is_an_alibi_file
    names = ["todos.kdl", "concerns/todos", "./unsafe", ".", "a/b.kdl"]

    assert_equal(names, Alibi::Request.new(names).alibi_files { [] })
  end

  def test_a_bare_word_is_an_error_that_says_how_to_name_a_file_of_that_name
    error = assert_raises(Alibi::UsageError) { Alibi::Request.new(["unsafe"]) }

    assert_equal("unsafe isn't an Alibi command: to check a file of that name, write ./unsafe", error.message)
  end

  def test_a_bare_word_is_an_error_among_alibi_files_and_before_a_double_dash
    assert_raises(Alibi::UsageError) { Alibi::Request.new(["a.kdl", "unsafe", "b.kdl"]) }
    assert_raises(Alibi::UsageError) { Alibi::Request.new(["unsafe", "--", "b.kdl"]) }
  end

  def test_every_argument_after_a_double_dash_is_an_alibi_file
    request = Alibi::Request.new(["a.kdl", "--", "unsafe", "--version", "--"])

    assert_empty(request.answers)
    assert_equal(["a.kdl", "unsafe", "--version", "--"], request.alibi_files { [] })
  end

  def test_a_double_dash_alone_names_no_alibi_file
    assert_equal(["conventional.kdl"], Alibi::Request.new(["--"]).alibi_files { ["conventional.kdl"] })
  end

  def test_an_option_before_a_double_dash_still_takes_no_alibi_file_after_it
    error = assert_raises(Alibi::UsageError) { Alibi::Request.new(["--help", "--", "FILE.kdl"]).answers }

    assert_equal("--version and --help take no command or alibi file", error.message)
  end

  def test_list_as_the_first_argument_is_a_command_and_names_no_alibi_file
    request = Alibi::Request.new(["list"])

    assert_predicate(request, :list?)
    assert_empty(request.answers)
    assert_equal([".config/alibi/todos.kdl"], request.alibi_files { [".config/alibi/todos.kdl"] })
  end

  def test_the_alibi_files_after_list_are_the_ones_to_list
    request = Alibi::Request.new(["list", "a.kdl", "dir/b.kdl"])

    assert_predicate(request, :list?)
    assert_equal(["a.kdl", "dir/b.kdl"], request.alibi_files { [] })
  end

  def test_every_argument_after_list_and_a_double_dash_is_an_alibi_file
    request = Alibi::Request.new(["list", "--", "unsafe", "list"])

    assert_equal(%w[unsafe list], request.alibi_files { [] })
  end

  def test_a_request_with_no_command_is_not_a_list
    refute_predicate(Alibi::Request.new([]), :list?)
    refute_predicate(Alibi::Request.new(["a.kdl"]), :list?)
  end

  def test_list_after_a_double_dash_is_an_alibi_file_and_no_command
    request = Alibi::Request.new(["--", "list"])

    refute_predicate(request, :list?)
    assert_equal(["list"], request.alibi_files { [] })
  end

  def test_list_is_a_command_only_as_the_first_argument
    message = "list is a command only as the first argument: to check a file of that name, write ./list"

    [%w[a.kdl list], %w[--version list], %w[list list]].each do |arguments|
      error = assert_raises(Alibi::UsageError) { Alibi::Request.new(arguments) }

      assert_equal(message, error.message, arguments.inspect)
    end
  end

  def test_an_option_beside_list_is_an_error
    [%w[list --help], %w[list --version a.kdl]].each do |arguments|
      error = assert_raises(Alibi::UsageError) { Alibi::Request.new(arguments).answers }

      assert_equal("--version and --help take no command or alibi file", error.message, arguments.inspect)
    end
  end

  def test_a_bare_word_after_list_is_an_error
    error = assert_raises(Alibi::UsageError) { Alibi::Request.new(%w[list unsafe]) }

    assert_equal("unsafe isn't an Alibi command: to check a file of that name, write ./unsafe", error.message)
  end
end
