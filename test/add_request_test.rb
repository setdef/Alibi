# frozen_string_literal: true

require "test_helper"

# What a command line asks of `alibi add`: one match, or each match that has no alibi.
class AddRequestTest < Minitest::Test
  SPEC = Alibi::UsageSpec.new
  private_constant(:SPEC)

  def test_a_command_line_that_names_a_match_is_for_that_one_match
    request = request("add", "todo.kdl", "lib/a.rb:2")

    refute_predicate(request, :walk?)
    assert_equal("lib/a.rb:2", request.address.to_s)
  end

  def test_a_command_line_that_names_no_match_is_a_walk
    assert_predicate(request("add", "todo.kdl"), :walk?)
    assert_predicate(request("add", "todo.kdl", "--no-input"), :walk?)
  end

  def test_the_request_for_one_match_of_a_walk_names_that_match_and_walks_no_more
    one = request("add", "todo.kdl").at("lib/a.rb:2:5")

    refute_predicate(one, :walk?)
    assert_equal(["todo.kdl", "lib/a.rb:2:5"], [one.alibi_file, one.address.to_s])
  end

  def test_a_walk_with_an_answer_flag_is_refused_naming_each_flag_given
    error = assert_raises(Alibi::UsageError) do
      request("add", "todo.kdl", "--reason-file", "r.txt", "--tried-file", "t.txt")
    end

    assert_equal(
      "--tried-file and --reason-file can't be used with no match, since a file of answers is for one match: name " \
        "the match, as alibi add todo.kdl PATH:LINE, or give no file of answers to walk each match with no alibi",
      error.message
    )
  end

  def test_a_walk_with_one_answer_flag_names_it_alone
    error = assert_raises(Alibi::UsageError) { request("add", "todo.kdl", "--evidence-file", "e.txt") }

    assert_includes(error.message, "--evidence-file can't be used with no match, since a file of answers")
  end

  def test_a_walk_with_help_and_an_answer_flag_is_not_refused
    assert_predicate(request("add", "--help", "--tried-file", "t.txt"), :walk?)
  end

  def test_a_command_line_with_no_alibi_file_is_refused_saying_how_to_name_one_match_or_walk_them_all
    error = assert_raises(Alibi::UsageError) { request("add", "--no-input") }

    assert_equal(
      "alibi add needs the alibi file to add alibis to: write alibi add FILE.kdl PATH:LINE for one match, or " \
        "alibi add FILE.kdl to walk each match with no alibi",
      error.message
    )
  end

  private def request(*arguments)
    Alibi::Request.new(SPEC.read(arguments)).add
  end
end
