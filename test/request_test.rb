# frozen_string_literal: true

require "test_helper"

class RequestTest < Minitest::Test
  USAGE = "Usage: alibi [FILE.kdl ...] [--version] [--help]"
  private_constant(:USAGE)

  def test_version_answers_with_the_version
    assert_equal([Alibi::VERSION], Alibi::Request.new(["--version"]).answers)
  end

  def test_help_answers_with_one_usage_line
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

    assert_equal("--version and --help take no alibi file", error.message)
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

    assert_equal("--version and --help take no alibi file", error.message)
  end
end
