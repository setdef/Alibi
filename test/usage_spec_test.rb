# frozen_string_literal: true

require "test_helper"

class UsageSpecTest < Minitest::Test
  SPEC = Alibi::UsageSpec.new
  private_constant(:SPEC)

  def test_no_arguments_make_a_command_line_with_nothing_in_it
    parsed = read

    refute_predicate(parsed, :list?)
    refute(parsed.flag?("help"))
    assert_empty(parsed.alibi_files)
  end

  def test_each_flag_is_one_the_command_line_uses
    parsed = read("--version", "--help")

    assert(parsed.flag?("help"))
    assert(parsed.flag?("version"))
  end

  def test_a_flag_that_isnt_used_isnt_one_the_command_line_uses
    refute(read("--help").flag?("version"))
  end

  def test_the_words_with_a_dot_or_a_slash_are_alibi_files
    parsed = read("a.kdl", "dir/b")

    refute_predicate(parsed, :list?)
    assert_equal(["a.kdl", "dir/b"], parsed.unseparated_files)
  end

  def test_a_word_that_names_no_flag_or_command_is_an_alibi_file_for_a_request_to_refuse
    assert_equal(%w[unsafe a.kdl], read("unsafe", "a.kdl").unseparated_files)
  end

  def test_the_words_after_a_separator_are_apart_from_those_before_it
    parsed = read("a.kdl", "--", "unsafe", "--help", "list")

    assert_equal(["a.kdl"], parsed.unseparated_files)
    assert_equal(["a.kdl", "unsafe", "--help", "list"], parsed.alibi_files)
    refute(parsed.flag?("help"))
  end

  def test_a_separator_alone_makes_no_alibi_file
    assert_empty(read("--").alibi_files)
  end

  def test_an_unknown_flag_is_an_error_with_the_message_of_usage
    error = assert_raises(Alibi::UsageError) { read("--bogus") }

    assert_equal("Invalid flag `--bogus`: no such flag", error.message)
  end

  def test_a_flag_that_is_only_part_of_a_name_is_an_error
    assert_raises(Alibi::UsageError) { read("--vers") }
  end

  def test_the_short_flags_usage_has_by_default_are_errors_that_say_no_such_flag
    ["-h", "-V", "-?"].each do |flag|
      error = assert_raises(Alibi::UsageError, flag) { read(flag) }

      assert_equal(["Invalid flag `#{flag}`: no such flag"], error.faults, flag)
    end
  end

  def test_help_is_no_command
    parsed = read("help")

    refute_predicate(parsed, :list?)
    assert_equal(["help"], parsed.unseparated_files)
  end

  # usage reads `--help=1` as `--help` and drops the value, where the OptionParser that read Alibi's command line before
  # refused it. This test records usage's answer, so that a release of usage-lib that refuses it fails the test.
  def test_a_flag_written_with_a_value_is_the_flag_and_the_value_is_dropped
    assert(read("--help=1").flag?("help"))
    assert(read("--version=x").flag?("version"))
  end

  def test_several_faults_are_an_error_that_keeps_each_fault_apart
    error = assert_raises(Alibi::UsageError) do
      read("add", "a.kdl", "--tried-file", "a", "--tried-file", "b", "--reason-file", "a", "--reason-file", "b")
    end

    assert_equal(
      ["--reason-file was given 2 times: give it once", "--tried-file was given 2 times: give it once"],
      error.faults
    )
  end

  def test_help_beside_every_fault_is_the_help_and_no_fault
    [%w[a.kdl --help], %w[--help a.kdl], %w[a.kdl --bogus --help], %w[--help --version a.kdl]].each do |arguments|
      parsed = read(*arguments)

      assert(parsed.flag?("help"))
      assert_empty(parsed.alibi_files, arguments.inspect)
    end
  end

  def test_version_beside_an_alibi_file_is_an_error_with_the_fault_of_usage
    error = assert_raises(Alibi::UsageError) { read("a.kdl", "--version") }

    assert_equal("Invalid flag `FILE`: conflicts with --version", error.message)
  end

  def test_a_fault_that_quotes_a_line_break_of_the_command_line_is_one_fault
    error = assert_raises(Alibi::UsageError) { read("--a\nb") }

    assert_equal(["Invalid flag `--a\nb`: no such flag"], error.faults)
  end

  # No input is known to make usage-lib panic, so the test stands in for the parse.
  def test_a_failure_inside_ferro_usage_lib_is_an_error_with_its_message
    panicking = Struct.new(:spec) do
      def explain(_words)
        raise(Ferro::UsageLib::Error, "usage-lib panicked: out of range")
      end
    end

    error = assert_raises(Alibi::Error) { Alibi::UsageSpec.new(parser: panicking).read([]) }

    assert_equal("ferro-usage_lib failed to read the command line: usage-lib panicked: out of range", error.message)
  end

  private def read(*arguments)
    SPEC.read(arguments)
  end
end
