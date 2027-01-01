# frozen_string_literal: true

require "test_helper"

module Alibi
  class UsageSpecListTest < Minitest::Test
    SPEC = UsageSpec.new
    private_constant(:SPEC)

    def test_the_reference_says_that_list_prints_the_snippet_and_all_four_answers
      reference = File.read(File.expand_path("../docs/reference/cli.md", __dir__)).gsub(/\s+/, " ")

      refute_includes(reference, "snippet and its reason")
      assert_includes(reference, "then its snippet and its four answers, indented")
      assert_includes(reference, "then its snippet and its four answers.")
    end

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
      parsed = read("--version", "list")

      refute_predicate(parsed, :list?)
      assert(parsed.flag?("version"))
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

    def test_the_help_flag_after_list_beside_an_alibi_file_is_the_help_of_the_command
      [["list", "a.kdl", "--help"], ["list", "--help", "a.kdl"]].each do |arguments|
        parsed = read(*arguments)

        assert_predicate(parsed, :list?, arguments.inspect)
        assert(parsed.flag?("help"))
        assert_empty(parsed.alibi_files, arguments.inspect)
      end
    end

    def test_the_version_flag_after_list_is_an_error
      error = assert_raises(UsageError) { read("list", "--version") }

      assert_equal("Invalid flag `--version`: no such flag", error.message)
    end

    def test_the_short_help_flag_after_list_is_an_error
      assert_raises(UsageError) { read("list", "-h") }
    end

    def test_the_id_flag_after_list_has_each_value_it_is_written_with_in_order
      parsed = read("list", "a.kdl", "--id", "0a916d4", "--id=3716f88", "--id", "0a916d4")

      assert(parsed.flag?("id"))
      assert_equal(%w[0a916d4 3716f88 0a916d4], parsed.values("id"))
      assert_equal(["a.kdl"], parsed.alibi_files)
    end

    def test_the_id_flag_may_come_before_the_alibi_file
      parsed = read("list", "--id", "0a916d4", "a.kdl")

      assert_equal(["0a916d4"], parsed.values("id"))
      assert_equal(["a.kdl"], parsed.alibi_files)
    end

    def test_a_command_line_without_the_id_flag_gives_no_id
      refute(read("list", "a.kdl").flag?("id"))
      assert_empty(read("list", "a.kdl").values("id"))
    end

    def test_an_id_flag_without_a_value_is_an_error
      error = assert_raises(UsageError) { read("list", "a.kdl", "--id") }

      assert_equal("Invalid flag `--id`: requires an argument", error.message)
    end

    def test_the_id_flag_is_only_the_flag_of_list
      error = assert_raises(UsageError) { read("--id", "0a916d4") }

      assert_equal("Invalid flag `--id`: no such flag", error.message)
    end

    def test_the_id_flag_after_a_separator_is_an_alibi_file
      parsed = read("list", "a.kdl", "--", "--id")

      assert_empty(parsed.values("id"))
      assert_equal(["a.kdl", "--id"], parsed.alibi_files)
    end

    private def read(*arguments)
      SPEC.read(arguments)
    end
  end
end
