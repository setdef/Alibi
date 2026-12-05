# frozen_string_literal: true

require "test_helper"

class ParsedCommandLineTest < Minitest::Test
  def test_a_command_line_with_nothing_in_it_has_no_command_flag_or_alibi_file
    parsed = Alibi::ParsedCommandLine.new

    refute_predicate(parsed, :list?)
    refute(parsed.flag?("help"))
    assert_empty(parsed.alibi_files + parsed.unseparated_files)
  end

  def test_list_is_the_command_it_names
    assert_predicate(Alibi::ParsedCommandLine.new(command: "list"), :list?)
    refute_predicate(Alibi::ParsedCommandLine.new(command: "list"), :init?)
  end

  def test_init_is_the_command_it_names
    assert_predicate(Alibi::ParsedCommandLine.new(command: "init"), :init?)
    refute_predicate(Alibi::ParsedCommandLine.new(command: "init"), :list?)
    refute_predicate(Alibi::ParsedCommandLine.new, :init?)
  end

  def test_remove_is_the_command_it_names
    assert_predicate(Alibi::ParsedCommandLine.new(command: "remove"), :remove?)
    refute_predicate(Alibi::ParsedCommandLine.new(command: "add"), :remove?)
    refute_predicate(Alibi::ParsedCommandLine.new(command: "remove"), :add?)
  end

  def test_a_command_with_nothing_after_it_is_bare
    assert_predicate(Alibi::ParsedCommandLine.new(command: "init"), :bare?)
    assert_predicate(Alibi::ParsedCommandLine.new, :bare?)
  end

  def test_a_command_with_a_flag_or_an_alibi_file_after_it_is_not_bare
    refute_predicate(Alibi::ParsedCommandLine.new(command: "init", flags: { "no-input": [] }), :bare?)
    refute_predicate(Alibi::ParsedCommandLine.new(command: "init", files_before_separator: ["a.kdl"]), :bare?)
    refute_predicate(Alibi::ParsedCommandLine.new(command: "init", files_after_separator: ["a.kdl"]), :bare?)
  end

  def test_each_command_alibi_has_is_named_by_a_word
    assert_equal(%w[add amend init list remove], Alibi::ParsedCommandLine::COMMANDS.sort)
  end

  def test_a_flag_is_one_that_the_command_line_names
    parsed = Alibi::ParsedCommandLine.new(flags: { version: [] })

    assert(parsed.flag?("version"))
    refute(parsed.flag?("help"))
  end

  def test_a_flag_has_the_values_it_was_written_with_in_that_order
    parsed = Alibi::ParsedCommandLine.new(flags: { help: [], id: %w[0a916d4 3716f88 0a916d4] })

    assert_equal(%w[0a916d4 3716f88 0a916d4], parsed.values("id"))
  end

  def test_a_flag_with_no_value_and_a_flag_that_is_not_used_have_no_values
    parsed = Alibi::ParsedCommandLine.new(flags: { help: [] })

    assert_empty(parsed.values("help"))
    assert_empty(parsed.values("id"))
  end

  def test_the_alibi_files_are_those_before_the_separator_and_then_those_after_it
    parsed = Alibi::ParsedCommandLine.new(files_before_separator: ["a.kdl"], files_after_separator: ["unsafe"])

    assert_equal(["a.kdl", "unsafe"], parsed.alibi_files)
    assert_equal(["a.kdl"], parsed.unseparated_files)
  end
end
