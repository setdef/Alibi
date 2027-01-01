# frozen_string_literal: true

require "test_helper"

module Alibi
  class VerdictTest < Minitest::Test
    FIRST = Match.new(path: "lib/a.rb", line: 1, text: "x # TODO")
    SECOND = Match.new(path: "lib/a.rb", line: 2, text: "y # TODO")
    THIRD = Match.new(path: "lib/b.rb", line: 4, text: "z # TODO")
    private_constant(:FIRST, :SECOND, :THIRD)

    def test_gives_the_matches_that_no_alibi_excuses_in_the_order_of_the_matches
      verdict = Verdict.new(
        paths: %w[lib/a.rb lib/b.rb], matches: [FIRST, SECOND, THIRD], excused: { SECOND => ["an alibi"] }
      )

      assert_equal([FIRST, THIRD], verdict.unexcused_matches)
    end

    def test_gives_none_when_every_match_has_an_alibi
      verdict = Verdict.new(paths: %w[lib/a.rb], matches: [FIRST], excused: { FIRST => ["an alibi"] })

      assert_empty(verdict.unexcused_matches)
    end

    def test_counts_a_match_that_has_several_alibis_as_excused_since_it_is_not_without_one
      verdict = Verdict.new(paths: %w[lib/a.rb], matches: [FIRST], excused: { FIRST => %w[one two] })

      assert_empty(verdict.unexcused_matches)
    end
  end
end
