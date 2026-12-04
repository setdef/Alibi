# frozen_string_literal: true

require "shellwords"
require "test_helper"

class UsageSpecHelpTest < Minitest::Test
  SPEC = Alibi::UsageSpec.new
  PARSED = Ferro::UsageLib::Spec.parse_file(File.expand_path("../alibi.usage.kdl", __dir__))
  EXAMPLES = PARSED.examples
  SUPPORT = [
    "Report a problem: #{PARSED.repository}/issues",
    "Documentation: #{PARSED.repository}/blob/trunk/README.md",
    "Source: #{PARSED.repository}",
  ].join("\n")
  private_constant(:SPEC, :PARSED, :EXAMPLES, :SUPPORT)

  def test_each_help_page_ends_with_where_to_report_a_problem_where_the_documentation_is_and_where_the_source_is
    [SPEC.help, SPEC.help("list")].each { |help| assert_operator(help, :end_with?, "\n\n#{SUPPORT}\n") }
  end

  def test_the_help_of_alibi_lists_each_exit_status_of_the_spec_before_the_support_lines
    statuses = PARSED.exit_codes.map(&:code)
    help = SPEC.help.split("\n\n#{SUPPORT}").first

    assert_equal([0, 1, 2], statuses)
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
    assert_includes(help, "  list  Print every alibi in the alibi files, with its ID")
    assert_includes(help, "--version  Print the version of Alibi, and exit")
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
    assert_includes(help, "Usage: alibi list [--help] [FILE]")
    assert_includes(help, "--help  Print how to use alibi list, and exit")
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

  private def accepted?(words)
    Alibi::Request.new(SPEC.read(words))
    true
  rescue Alibi::UsageError
    false
  end
end
