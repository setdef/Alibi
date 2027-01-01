# frozen_string_literal: true

require "alibi_check"
require "alibi_ids"
require "stringio"
require "test_helper"

module Alibi
  class AlibiIdMessagesTest < Minitest::Test
    include AlibiCheck

    # In order: stale, ambiguous, holding no match, holding several, occurrence past them, and two that excuse one
    # match.
    KINDS = [
      ["z # TODO"],
      ["end"],
      ["def b"],
      ["y # TODO # TODO"],
      ["y # TODO # TODO", 3],
      ["x # TODO\nend"],
      ["def a\nx # TODO"],
    ].freeze
    MATCH_LINE = %r{\Alib/a\.rb:\d+:   [xy] # TODO}
    private_constant(:KINDS, :MATCH_LINE)

    def test_two_alibis_whose_snippets_begin_with_the_same_line_have_different_ids
      verdict = check(alibi("def a\nx # TODO"), alibi("def a\ny # TODO"), file: "")

      assert_equal([stale("def a\nx # TODO"), stale("def a\ny # TODO")], verdict.map(&:to_s))
    end

    def test_the_path_and_the_occurrence_tell_alibis_with_the_same_snippet_apart
      verdict = check(
        alibi("x # TODO"),
        alibi("x # TODO", path: "lib/b.rb"),
        alibi("x # TODO", occurrence: 2),
        file: ""
      )
      expected = [stale("x # TODO"), stale("x # TODO", path: "lib/b.rb"), stale("x # TODO", occurrence: 2)]

      assert_equal(expected, verdict.map(&:to_s))
    end

    def test_every_line_report_prints_about_an_alibi_has_the_id_of_that_alibi
      lines = about_alibis
      named = lines.flat_map { it.scan(/the alibi (\h{7}) for/).flatten }

      assert_equal(KINDS.size - 1, lines.size)
      assert_equal(ids.to_set, named.to_set)
    end

    def test_the_line_for_each_kind_of_alibi_that_excuses_no_match_names_it
      crowded, *others = about_alibis
      lines = others.zip(ids.take(5), ["matches nothing", *["excuses no match, since"] * 4])

      lines.each { |line, id, says| assert_match(/the alibi #{id} for .* #{says}/, line) }
      assert_includes(crowded, "the alibi #{ids[5]} for \"x # TODO\" on lines 2 to 3 and the alibi #{ids[6]} for ")
    end

    private def stale(snippet, path: "lib/a.rb", occurrence: nil)
      "#{path}: #{AlibiIds.called(snippet, path:, occurrence:)} #{STALE}"
    end

    private def ids
      KINDS.map { |snippet, occurrence| AlibiIds.id(snippet, occurrence:) }
    end

    private def about_alibis
      out = StringIO.new
      verdict = check(*KINDS.map { |snippet, occurrence| alibi(snippet, occurrence:) })
      Report.new("t.kdl", verdict, "fix the code").write(out)
      out.string.lines.drop(1).grep_v(MATCH_LINE)
    end
  end
end
