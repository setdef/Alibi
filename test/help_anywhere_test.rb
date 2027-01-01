# frozen_string_literal: true

require "test_helper"

module Alibi
  class HelpAnywhereTest < Minitest::Test
    def test_a_command_line_without_help_is_read_as_it_is
      assert_equal(%w[add a.kdl lib/a.rb:2], arguments("add", "a.kdl", "lib/a.rb:2"))
      assert_empty(arguments)
    end

    def test_help_at_the_end_of_a_command_is_the_help_of_the_command_whatever_comes_before_it
      assert_equal(%w[add --help], arguments("add", "a.kdl", "lib/a.rb:2", "--tried-file", "t.txt", "--help"))
    end

    def test_help_before_the_rest_of_a_command_line_is_the_help_of_its_command_too
      assert_equal(%w[init --help], arguments("init", "--help", "a.kdl", "--files", "x", "--files", "y"))
    end

    def test_every_command_gets_its_own_help
      ParsedCommandLine::COMMANDS.each do |command|
        assert_equal([command, "--help"], arguments(command, "x.kdl", "--bogus", "--help"), command)
      end
    end

    def test_help_beside_files_and_no_command_is_the_help_of_alibi
      assert_equal(%w[--help], arguments("a.kdl", "--help"))
      assert_equal(%w[--help], arguments("--help", "a.kdl"))
    end

    def test_a_command_that_is_not_the_first_word_is_no_command
      assert_equal(%w[--help], arguments("a.kdl", "list", "--help"))
      assert_equal(%w[--help], arguments("--help", "list"))
    end

    def test_faults_beside_help_are_left_out_with_the_rest_of_the_command_line
      assert_equal(%w[--help], arguments("--bogus", "--help", "-h"))
      assert_equal(%w[list --help], arguments("list", "--id", "--help"))
    end

    def test_version_beside_help_stays_for_alibi_and_no_command_has_it
      assert_equal(%w[--help --version], arguments("a.kdl", "--version", "--help"))
      assert_equal(%w[list --help], arguments("list", "--version", "--help"))
    end

    def test_version_written_with_a_value_is_version_as_usage_reads_it
      assert_equal(%w[--help --version], arguments("a.kdl", "--version=1", "--help"))
    end

    def test_help_written_with_a_value_is_help_as_usage_reads_it
      assert_equal(%w[list --help], arguments("list", "a.kdl", "--help=1"))
    end

    def test_a_word_after_a_separator_is_a_file_and_never_help
      assert_equal(["a.kdl", "--", "--help"], arguments("a.kdl", "--", "--help"))
      assert_equal(%w[list --help], arguments("list", "--help", "--", "--help"))
    end

    private def arguments(*words)
      HelpAnywhere.new(words).arguments
    end
  end
end
