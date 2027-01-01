# frozen_string_literal: true

require "test_helper"

module Alibi
  class RequestInitTest < Minitest::Test
    BARE = "unsafe isn't an Alibi command: to check a file of that name, write ./unsafe"
    INIT_FIRST = "init is a command only as the first argument: to check a file of that name, write ./init"
    FLAGS = { files: ["**/*.rb"], pattern: ["#\\s*rubocop"] }.freeze
    FILES_MISSING = "--files is missing: write the glob of the files the alibi file applies to, as --files=GLOB, " \
      "or start from an example with --example NAME"
    PATTERN_MISSING = "--pattern is missing: write the regular expression that finds what it bans, as " \
      "--pattern=REGEX, or start from an example with --example NAME"
    NO_FILE = "alibi init needs the alibi file to write: write alibi init FILE.kdl --files=GLOB --pattern=REGEX, " \
      "or alibi init FILE.kdl --example NAME"
    HELP = Object.new.tap do |spec|
      spec.define_singleton_method(:help) do |command = nil|
        "help of #{command.inspect}\n"
      end
    end
    private_constant(:BARE, :INIT_FIRST, :FLAGS, :FILES_MISSING, :PATTERN_MISSING, :NO_FILE, :HELP)

    def test_init_that_isnt_first_is_a_command_in_the_wrong_place_and_an_error_as_list_is
      error = assert_raises(UsageError) { request(files_before_separator: ["a.kdl", "init"]) }

      assert_equal(INIT_FIRST, error.message)
    end

    def test_init_after_init_is_an_error_too
      words = { command: "init", flags: FLAGS, files_before_separator: ["init"] }
      error = assert_raises(UsageError) { request(**words) }

      assert_equal(INIT_FIRST, error.message)
    end

    def test_a_bare_word_after_init_is_an_error
      words = { command: "init", flags: FLAGS, files_before_separator: ["unsafe"] }
      error = assert_raises(UsageError) { request(**words) }

      assert_equal(BARE, error.message)
    end

    def test_the_command_init_is_an_init_and_not_a_list
      request = request(command: "init", flags: FLAGS, files_before_separator: ["a.kdl"])

      assert_predicate(request.init, :asked?)
      refute_predicate(request, :list?)
    end

    def test_the_alibi_file_to_write_is_the_one_the_command_line_names
      assert_equal("a.kdl", request(command: "init", flags: FLAGS, files_before_separator: ["a.kdl"]).init.alibi_file)
      assert_equal("unsafe", request(command: "init", flags: FLAGS, files_after_separator: ["unsafe"]).init.alibi_file)
    end

    def test_the_glob_and_the_pattern_are_the_values_of_the_flags
      request = request(command: "init", flags: FLAGS, files_before_separator: ["a.kdl"])

      assert_equal("**/*.rb", request.init.option("files"))
      assert_equal("#\\s*rubocop", request.init.option("pattern"))
    end

    def test_a_flag_the_command_line_leaves_out_has_no_option
      assert_nil(request(command: "init", flags: FLAGS, files_before_separator: ["a.kdl"]).init.option("about-file"))
    end

    def test_an_editor_is_welcome_unless_no_input_is_passed
      welcome = request(command: "init", flags: FLAGS, files_before_separator: ["a.kdl"])
      refused = request(command: "init", flags: FLAGS.merge("no-input": []), files_before_separator: ["a.kdl"])

      assert_predicate(welcome.init, :input?)
      refute_predicate(refused.init, :input?)
    end

    def test_init_without_files_and_pattern_is_an_error_that_names_each_flag
      assert_equal([FILES_MISSING, PATTERN_MISSING], faults_of({}))
    end

    def test_init_without_pattern_is_an_error_that_names_it
      assert_equal([PATTERN_MISSING], faults_of({ files: ["x"] }))
    end

    def test_init_without_files_is_an_error_that_names_it
      assert_equal([FILES_MISSING], faults_of({ pattern: ["x"] }))
    end

    def test_init_with_an_example_needs_neither_files_nor_pattern
      assert_predicate(
        request(command: "init", flags: { example: ["todo-never"] }, files_before_separator: ["a.kdl"]).init,
        :asked?
      )
    end

    def test_init_without_an_alibi_file_is_an_error_that_says_what_to_write
      error = assert_raises(UsageError) { request(command: "init", flags: FLAGS) }

      assert_equal([NO_FILE], error.faults)
    end

    def test_init_with_no_arguments_is_a_bare_command_that_asks_for_its_help_page_and_not_for_faults
      error = assert_raises(BareCommand) { request(command: "init") }

      err = StringIO.new
      error.explain_to(err, HELP, [])

      assert_equal("help of \"init\"\n", err.string)
    end

    def test_init_with_only_a_flag_is_still_a_fault_for_each_thing_it_needs
      error = assert_raises(UsageError) { request(command: "init", flags: { "no-input": [] }) }

      assert_equal([NO_FILE, FILES_MISSING, PATTERN_MISSING], error.faults)
    end

    def test_init_with_help_needs_nothing_else_and_asks_for_the_help_of_the_command
      assert_equal(["help of \"init\"\n"], request(command: "init", flags: { help: [] }).answers(HELP))
    end

    private def faults_of(flags)
      error = assert_raises(UsageError) { request(command: "init", flags:, files_before_separator: ["a.kdl"]) }
      error.faults
    end

    private def request(**)
      Request.new(ParsedCommandLine.new(**))
    end
  end
end
