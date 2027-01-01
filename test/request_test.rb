# frozen_string_literal: true

require "test_helper"

module Alibi
  class RequestTest < Minitest::Test
    BARE = "unsafe isn't an Alibi command: to check a file of that name, write ./unsafe"
    LIST_FIRST = "list is a command only as the first argument: to check a file of that name, write ./list"
    USAGE_SPEC = Object.new.tap do |spec|
      spec.define_singleton_method(:help) { |command = nil| "help of #{command.inspect}\n" }
    end
    private_constant(:BARE, :LIST_FIRST, :USAGE_SPEC)

    def test_the_version_flag_asks_for_the_version
      assert_equal([VERSION], request(flags: { version: [] }).answers(USAGE_SPEC))
    end

    def test_the_help_flag_asks_for_the_help_of_the_usage_spec
      assert_equal(["help of nil\n"], request(flags: { help: [] }).answers(USAGE_SPEC))
    end

    def test_the_help_flag_of_the_command_list_asks_for_the_help_of_that_command
      request = request(command: "list", flags: { help: [] })

      assert_equal(["help of \"list\"\n"], request.answers(USAGE_SPEC))
    end

    def test_both_flags_ask_for_the_version_before_the_help_whatever_their_order
      assert_equal([VERSION, "help of nil\n"], request(flags: { help: [], version: [] }).answers(USAGE_SPEC))
    end

    def test_alibi_files_ask_for_no_answer
      request = request(files_before_separator: ["a.kdl", "b.kdl"])

      assert_empty(request.answers(USAGE_SPEC))
      assert_equal(["a.kdl", "b.kdl"], request.alibi_files { ["conventional.kdl"] })
    end

    def test_with_no_alibi_file_names_the_ones_the_block_gives
      assert_equal(["conventional.kdl"], request.alibi_files { ["conventional.kdl"] })
    end

    def test_an_argument_with_a_dot_or_a_slash_is_an_alibi_file
      names = ["todos.kdl", "concerns/todos", "./unsafe", ".", "a/b.kdl"]

      assert_equal(names, request(files_before_separator: names).alibi_files { [] })
    end

    def test_a_bare_word_is_an_error_that_says_how_to_name_a_file_of_that_name
      error = assert_raises(UsageError) { request(files_before_separator: ["unsafe"]) }

      assert_equal(BARE, error.message)
    end

    def test_a_bare_word_is_an_error_among_alibi_files_before_the_separator
      assert_raises(UsageError) { request(files_before_separator: ["a.kdl", "unsafe", "b.kdl"]) }
      assert_raises(UsageError) { request(files_before_separator: ["unsafe"], files_after_separator: ["b.kdl"]) }
    end

    def test_every_argument_after_the_separator_is_an_alibi_file
      request = request(files_before_separator: ["a.kdl"], files_after_separator: ["unsafe", "--version", "--"])

      assert_equal(["a.kdl", "unsafe", "--version", "--"], request.alibi_files { [] })
    end

    def test_the_command_list_is_a_list_and_names_no_alibi_file
      request = request(command: "list")

      assert_predicate(request, :list?)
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

    def test_list_before_the_separator_is_a_command_that_isnt_first_and_an_error
      [
        { files_before_separator: ["a.kdl", "list"] },
        { flags: { version: [] }, files_before_separator: ["list"] },
        { command: "list", files_before_separator: ["list"] },
      ].each do |words|
        error = assert_raises(UsageError) { request(**words) }

        assert_equal(LIST_FIRST, error.message, words.inspect)
      end
    end

    def test_a_bare_word_after_list_is_an_error
      error = assert_raises(UsageError) { request(command: "list", files_before_separator: ["unsafe"]) }

      assert_equal(BARE, error.message)
    end

    private def request(**)
      Request.new(ParsedCommandLine.new(**))
    end
  end
end
