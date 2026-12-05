# frozen_string_literal: true

require "alibi_check"
require "alibi_ids"
require "test_helper"

# A line about one alibi that fails ends with the command line that lists it, once the check has the alibi file's name.
class AlibiFailureCommandLinesTest < Minitest::Test
  include AlibiCheck

  # In order: stale, ambiguous, holds no match, holds several, and occurrence past them.
  KINDS = [["z # TODO"], ["end"], ["def b"], ["y # TODO # TODO"], ["y # TODO # TODO", 3]].freeze
  private_constant(:KINDS)

  def test_each_line_about_an_alibi_that_fails_ends_with_the_command_line_that_lists_it
    lines = check_lines("a.kdl").grep_v(%r{\Alib/a\.rb:\d+: +[xy] # TODO})

    assert_equal(KINDS.size, lines.size)
    KINDS.zip(lines).each do |(snippet, occurrence), line|
      id = AlibiIds.id(snippet, occurrence:)

      assert_operator(line, :end_with?, "; to see it, run alibi list a.kdl --id #{id}", line)
    end
  end

  def test_the_command_line_names_the_alibi_file_as_given_in_the_way_a_shell_reads_it_the_same_on_every_system
    line = check_lines("unsafe").find { |text| text.include?("matches nothing") }

    assert_operator(line, :end_with?, "run alibi list ./unsafe --id #{AlibiIds.id('z # TODO')}", line)
  end

  def test_the_command_line_has_the_digits_of_the_id_that_tell_the_alibi_apart_from_the_others_in_its_file
    seven = %w[x46196 x61974]
    lines = check(*seven.map { alibi(it) }, file: "", name: "a.kdl").map(&:to_s)

    assert_equal(
      seven.map { "; to see it, run alibi list a.kdl --id #{AlibiIds.id(it, length: 8)}" },
      lines.map { it[/; to see it.*\z/] }
    )
  end

  def test_a_line_about_a_match_is_as_it_was
    lines = Set.new(check_lines("a.kdl").grep(%r{\Alib/a\.rb:\d+: +[xy] # TODO}))

    assert_equal(Set["lib/a.rb:2:   x # TODO", "lib/a.rb:6:   x # TODO", "lib/a.rb:7:   y # TODO # TODO"], lines)
  end

  def test_a_line_about_a_match_with_several_alibis_ends_with_the_match_as_it_did
    verdict = check(alibi("x # TODO\nend"), alibi("def a\nx # TODO"), name: "a.kdl")
    line = verdict.map(&:to_s).find { it.include?("alibis excuse this match") }

    assert_operator(line, :end_with?, "keep one:   x # TODO")
    refute_includes(line, "alibi list")
  end

  def test_with_no_name_for_the_alibi_file_a_line_says_nothing_of_a_command_line
    verdict = check(*KINDS.map { |snippet, occurrence| alibi(snippet, occurrence:) })

    refute_match(/alibi list/, verdict.to_a.join)
  end

  private def check_lines(name)
    check(*KINDS.map { |snippet, occurrence| alibi(snippet, occurrence:) }, name:).map(&:to_s)
  end
end
