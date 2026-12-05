# frozen_string_literal: true

require "shellwords"
require "test_helper"

class UsageSpecHelpTest < Minitest::Test
  SPEC = Alibi::UsageSpec.new
  PARSED = Ferro::UsageLib::Spec.parse_file(File.expand_path("../alibi.usage.kdl", __dir__))
  EXAMPLES = PARSED.examples
  README = "#{PARSED.repository}/blob/trunk/README.md".freeze
  private_constant(:SPEC, :PARSED, :EXAMPLES, :README)

  def test_the_help_of_alibi_ends_with_where_to_report_a_problem_where_the_documentation_is_and_where_the_source_is
    assert_operator(SPEC.help, :end_with?, "\n\n#{support("Documentation: #{README}")}\n")
  end

  def test_the_help_of_list_ends_with_the_support_lines_and_the_part_of_the_documentation_that_is_about_list
    # usage-lib breaks the line after the label, since the link is longer than the 80 columns of the page.
    assert_operator(SPEC.help("list"), :end_with?, "\n\n#{support("Documentation:\n#{README}#listing-the-alibis")}\n")
  end

  def test_the_anchor_that_the_help_of_list_links_to_is_a_heading_of_the_readme
    assert_includes(File.read(File.expand_path("../README.md", __dir__)), "\n### Listing the alibis\n")
  end

  def test_the_help_of_alibi_lists_each_exit_status_of_the_spec_before_the_support_lines
    statuses = PARSED.exit_codes.map(&:code)
    help = SPEC.help.split("\n\n#{support("Documentation: #{README}")}").first

    assert_equal([0, 1, 2, 130], statuses)
    assert_empty(statuses.reject { |status| help.match?(/^Exit statuses:\n(?:  - .*\n)*  - #{status}: \S/) })
  end

  def test_the_help_of_alibi_has_the_examples_before_the_exit_statuses
    assert_operator(SPEC.help.index("Examples:"), :<, SPEC.help.index("Exit statuses:"))
  end

  def test_the_help_starts_with_what_alibi_is_for
    assert_equal("Fail your build when a pattern you ban turns up in your project's files", SPEC.help.lines.first.chomp)
  end

  def test_the_help_says_how_to_use_alibi_and_the_command_and_flags_it_has
    help = SPEC.help

    assert_includes(help, "Usage: alibi [--help] [--version] [FILE]")
    assert_includes(help, "  list    Print every alibi in the alibi files, with its ID")
    assert_includes(help, "--version  Print the version of Alibi, and exit")
  end

  def test_the_help_lists_remove_with_what_it_does
    assert_includes(SPEC.help, "  remove  Take alibis out of an alibi file, by their IDs")
  end

  def test_the_help_lists_no_command_alibi_doesnt_have
    refute_match(/^\s+help\s/, SPEC.help.split("\nFlags:").first)
  end

  def test_the_help_has_each_example_of_the_spec
    assert_operator(EXAMPLES.size, :>, 3)
    assert_empty(EXAMPLES.reject { |example| SPEC.help.include?("$ #{example.code}") })
  end

  def test_the_help_of_list_starts_with_what_the_command_is_for_and_has_its_usage_and_flag
    help = SPEC.help("list")

    assert_equal("Print every alibi in the alibi files, with its ID", help.lines.first.chomp)
    assert_includes(help, "Usage: alibi list [--help] [--id <ID>] [FILE]")
    assert_includes(help, "--help     Print how to use alibi list, and exit")
  end

  def test_the_help_of_list_says_what_the_id_flag_does_and_that_it_may_be_repeated
    assert_includes(SPEC.help("list"), "--id <ID>  List only the alibi whose ID starts with ID; may be repeated")
  end

  def test_the_help_of_list_has_an_example_of_the_id_flag
    assert_includes(SPEC.help("list"), "    $ alibi list .config/alibi/rubocop-disable-never.kdl --id 0a916d4\n")
  end

  def test_the_help_of_init_has_an_example_of_each_way_to_start_an_alibi_file
    help = SPEC.help("init")

    assert_includes(help, %(    $ alibi init .config/alibi/rubocop-disable-never.kdl "--files=**/*.rb" "--pattern=))
    assert_includes(help, "    $ alibi init .config/alibi/rubocop-disable-never.kdl --example rubocop-disable-never\n")
  end

  def test_every_example_in_the_help_of_init_is_a_command_line_that_alibi_accepts
    codes = SPEC.help("init").lines.grep(/^    \$ /).map { |line| line.delete_prefix("    $ ").chomp }

    assert_operator(codes.size, :>=, 2)
    assert_empty(codes.reject { |code| accepted?(Shellwords.split(code).drop(1)) })
  end

  def test_the_help_of_init_ends_with_the_support_lines_and_the_part_of_the_documentation_that_is_about_init
    documentation = support("Documentation:\n#{README}#writing-an-alibi-file")

    assert_operator(SPEC.help("init"), :end_with?, "\n\n#{documentation}\n")
  end

  def test_the_anchor_that_the_help_of_init_links_to_is_a_heading_of_the_readme
    assert_includes(File.read(File.expand_path("../README.md", __dir__)), "\n### Writing an alibi file\n")
  end

  def test_the_help_of_list_is_not_the_help_of_alibi
    refute_equal(SPEC.help, SPEC.help("list"))
    refute_includes(SPEC.help("list"), "--version")
  end

  def test_the_help_offers_no_short_flag_since_alibi_refuses_them_all
    [SPEC.help, SPEC.help("list")].each { |help| refute_match(/^\s*-[[:alnum:]?]\s/, help) }
  end

  def test_the_help_has_no_color
    refute_includes(SPEC.help, "\e[")
  end

  def test_every_example_of_the_spec_is_a_command_line_that_alibi_accepts
    refused = EXAMPLES.reject { |example| accepted?(Shellwords.split(example.code).drop(1)) }

    assert_empty(refused.map(&:code))
  end

  # On Windows, Ruby expands a wildcard in an argument, whatever the quotes around it, unless the word starts with `--`.
  def test_every_example_of_the_spec_gives_a_glob_and_a_pattern_with_an_equals_sign_and_never_a_space
    examples = [*EXAMPLES, *PARSED.cmd.subcommands.values.flat_map(&:examples)]
    spaced = examples.select { |example| "#{example.code}\n#{example.help}".match?(/--(?:files|pattern)(?:\s|\z)/) }

    assert_operator(examples.count { |example| example.code.match?(/--(?:files|pattern)=/) }, :>=, 2)
    assert_empty(spaced.map(&:code))
  end

  private def support(documentation)
    ["Report a problem: #{PARSED.repository}/issues", documentation, "Source: #{PARSED.repository}"].join("\n")
  end

  private def accepted?(words)
    Alibi::Request.new(SPEC.read(words))
    true
  rescue Alibi::UsageError
    false
  end
end
