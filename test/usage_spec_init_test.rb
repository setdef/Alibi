# frozen_string_literal: true

require "test_helper"

module Alibi
  class UsageSpecInitTest < Minitest::Test
    SPEC = UsageSpec.new
    private_constant(:SPEC)

    def test_init_as_the_first_argument_is_the_command_with_its_alibi_file
      parsed = read("init", "a.kdl", "--files", "**/*.rb", "--pattern", "#\\s*x")

      assert_predicate(parsed, :init?)
      assert_equal(["a.kdl"], parsed.alibi_files)
    end

    def test_the_flags_have_the_values_they_were_written_with
      parsed = read("init", "a.kdl", "--files", "**/*.rb", "--pattern", "#\\s*x", "--no-input", "--about-file", "-")

      assert_equal(["**/*.rb"], parsed.values("files"))
      assert_equal(["#\\s*x"], parsed.values("pattern"))
      assert_equal(["-"], parsed.values("about-file"))
    end

    def test_the_flags_may_come_before_the_alibi_file_and_take_their_value_after_an_equals_sign
      parsed = read("init", "--files=**/*.rb", "--pattern=x", "a.kdl")

      assert_equal(["a.kdl"], parsed.alibi_files)
      assert_equal(["**/*.rb"], parsed.values("files"))
    end

    def test_an_alibi_file_after_the_separator_is_the_one_to_write
      assert_equal(["unsafe"], read("init", "--files", "x", "--pattern", "y", "--", "unsafe").alibi_files)
    end

    def test_the_help_flag_after_init_is_the_help_of_the_command_and_needs_no_alibi_file
      parsed = read("init", "--help")

      assert_predicate(parsed, :init?)
      assert(parsed.flag?("help"))
    end

    def test_the_example_flag_conflicts_with_the_pattern_and_the_about_file
      ["--pattern", "--about-file"].each do |flag|
        error = assert_raises(UsageError) { read("init", "a.kdl", "--example", "e", flag, "x") }

        assert_equal(["Invalid flag `--example`: conflicts with #{flag}"], error.faults)
      end
    end

    def test_the_example_flag_goes_with_the_glob
      parsed = read("init", "a.kdl", "--example", "ts-ignore-never", "--files", "src/**/*.ts")

      assert_equal(["ts-ignore-never"], parsed.values("example"))
      assert_equal(["src/**/*.ts"], parsed.values("files"))
    end

    def test_a_flag_that_takes_a_value_is_a_fault_when_it_is_given_twice_and_names_the_flag
      %w[--files --pattern --example --about-file].each do |flag|
        error = assert_raises(UsageError) { read("init", "a.kdl", flag, "x", flag, "y") }

        assert_equal(["#{flag} was given 2 times: give it once"], error.faults)
      end
    end

    def test_the_help_flag_beside_a_flag_given_twice_is_the_help_of_the_command_and_no_fault
      parsed = read("init", "--help", "--files", "a", "--files", "b")

      assert_predicate(parsed, :init?)
      assert(parsed.flag?("help"))
    end

    def test_the_help_flag_beside_an_alibi_file_and_a_flag_given_twice_is_the_help_of_the_command_and_no_fault
      parsed = read("init", "a.kdl", "--help", "--files", "a", "--files", "b")

      assert_predicate(parsed, :init?)
      assert(parsed.flag?("help"))
      assert_empty(parsed.alibi_files)
    end

    def test_a_flag_given_twice_is_a_fault_with_an_equals_sign_too
      error = assert_raises(UsageError) { read("init", "a.kdl", "--files=x", "--files=y") }

      assert_equal(["--files was given 2 times: give it once"], error.faults)
    end

    def test_a_flag_given_three_times_says_how_many_times
      error = assert_raises(UsageError) { read("init", "a.kdl", "--files", "x", "--files", "y", "--files", "z") }

      assert_equal(["--files was given 3 times: give it once"], error.faults)
    end

    def test_each_of_several_faults_is_in_its_own_words
      arguments = %w[init a.kdl --example e --example f --pattern p --pattern q]
      error = assert_raises(UsageError) { read(*arguments) }
      faults = error.faults

      assert_equal("Invalid flag `--example`: conflicts with --pattern", faults.first)
      assert_equal(%w[--example --pattern].map { |flag| "#{flag} was given 2 times: give it once" }, faults.drop(1))
    end

    def test_every_flag_that_the_spec_limits_takes_at_most_one_value
      # UsageFault says to give the flag once, which is right only while this holds.
      root = Ferro::UsageLib::Spec.parse_file(File.expand_path("../alibi.usage.kdl", __dir__)).cmd
      limits = [root, *root.subcommands.values].flat_map { |command| command.flags.filter_map(&:var_max) }

      refute_empty(limits)
      assert_equal([1], limits.uniq)
    end

    def test_a_second_alibi_file_is_a_fault
      error = assert_raises(UsageError) { read("init", "a.kdl", "b.kdl") }

      assert_equal(["unexpected word: b.kdl"], error.faults)
    end

    def test_a_flag_that_init_lacks_is_a_fault
      error = assert_raises(UsageError) { read("init", "a.kdl", "--id", "x") }

      assert_equal(["Invalid flag `--id`: no such flag"], error.faults)
    end

    def test_the_flags_of_init_are_not_flags_of_a_check_or_a_list
      assert_raises(UsageError) { read("a.kdl", "--files", "x") }
      assert_raises(UsageError) { read("list", "--pattern", "x") }
    end

    def test_the_hint_for_a_command_line_that_starts_with_init_is_the_help_of_init
      assert_equal("run alibi init --help to see how to use alibi init", SPEC.hint(%w[init a.kdl --bogus]))
    end

    def test_the_help_of_init_says_where_a_glob_starts
      words = SPEC.help("init").split.join(" ")

      assert_includes(words, "The glob of the files the alibi file applies to, from the project root --help")
    end

    private def read(*arguments)
      SPEC.read(arguments)
    end
  end
end
