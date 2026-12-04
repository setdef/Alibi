# frozen_string_literal: true

require "shellwords"
require "test_helper"

class UsageSpecHelpTest < Minitest::Test
  SPEC = Alibi::UsageSpec.new
  EXAMPLES = Ferro::UsageLib::Spec.parse_file(File.expand_path("../alibi.usage.kdl", __dir__)).examples
  private_constant(:SPEC, :EXAMPLES)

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
