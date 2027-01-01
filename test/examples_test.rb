# frozen_string_literal: true

require "fileutils"
require "test_helper"
require "tmpdir"

module Alibi
  class ExamplesTest < Minitest::Test
    EXAMPLE = <<~KDL
      // Bans TODO.
      //
      // Fix the code instead.
      files "lib/**/*.rb"
      pattern "TODO"
    KDL
    private_constant(:EXAMPLE)

    def setup
      @folder = Dir.mktmpdir("alibi-examples-")
      File.write(File.join(@folder, "todo-never.kdl"), EXAMPLE)
      File.write(File.join(@folder, "fixme-never.kdl"), EXAMPLE.sub("TODO", "FIXME"))
      File.write(File.join(@folder, "README.md"), "not an example\n")
    end

    def teardown
      FileUtils.remove_entry(@folder)
    end

    def test_the_names_are_those_of_the_kdl_files_in_the_folder_without_kdl_in_order
      assert_equal(%w[fixme-never todo-never], Examples.new(@folder).names)
    end

    def test_an_example_is_the_alibi_file_of_that_name
      example = Examples.new(@folder).named("todo-never")

      assert_equal("lib/**/*.rb", example.glob)
      assert_equal("TODO", example.pattern)
    end

    def test_the_examples_that_match_a_glob_and_a_pattern_are_all_those_that_have_both
      examples = Examples.new(@folder)

      assert_equal(%w[fixme-never todo-never], examples.matching("lib/**/*.rb", "TODO"))
      assert_empty(examples.matching("src/**/*.rb", "TODO"))
      assert_empty(examples.matching("lib/**/*.rb", "TODOS"))
    end

    def test_no_example_matches_a_glob_or_a_pattern_that_is_missing
      examples = Examples.new(@folder)

      assert_empty(examples.matching(nil, "TODO"))
      assert_empty(examples.matching("lib/**/*.rb", nil))
    end

    def test_an_example_that_is_not_there_is_an_error_that_lists_the_names_there_are
      error = assert_raises(Error) { Examples.new(@folder).named("todo") }

      assert_equal("no example is named todo: the examples are fixme-never and todo-never", error.message)
    end

    def test_a_name_that_leaves_the_folder_is_no_example_and_reads_no_file
      File.write(File.join(File.dirname(@folder), "outside.kdl"), EXAMPLE)

      assert_raises(Error) { Examples.new(@folder).named("../outside") }
    ensure
      FileUtils.rm_f(File.join(File.dirname(@folder), "outside.kdl"))
    end

    def test_the_examples_of_the_project_are_the_ones_that_the_program_carries
      names = Examples.new.names

      assert_includes(names, "rubocop-disable-never")
      assert_includes(names, "ts-nocheck-never")
    end

    def test_every_example_of_the_project_says_in_its_opening_comment_what_it_bans_and_why
      examples = Examples.new

      assert(examples.names.none? { |name| examples.named(name).about.empty? })
    end
  end
end
