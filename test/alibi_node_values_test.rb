# frozen_string_literal: true

require "alibi_ids"
require "alibi_source"
require "test_helper"

module Alibi
  class AlibiNodeValuesTest < Minitest::Test
    include AlibiSource

    BODY = %(snippet "x"\n  reason "r"\n)
    BAD_STRINGS = [
      %(X "a" "b"), "X 1", "X", %(X "a" k="v"), %(X k="v"), %(X "a" {\n    b\n  }), %((t)X "a"), %(X (t)"a")
    ].freeze
    BAD_INTEGERS = [
      "occurrence",
      "occurrence n=1",
      %(occurrence "1"),
      "occurrence 1.5",
      "occurrence 1 2",
      "occurrence #null",
      %(occurrence 1 {\n    a\n  }),
    ].freeze
    BLANK = "has a blank reason: say why its match is necessary here, for a reader who wasn't there"
    SHARED = "#{AlibiIds.called('x', path: 'a')} in a and #{AlibiIds.called('y', path: 'b')} in b share a reason, " \
      "whitespace aside: give each its own, since a reason argues for one place".freeze
    private_constant(:BODY, :BAD_STRINGS, :BAD_INTEGERS, :BLANK, :SHARED)

    def test_a_snippet_is_one_string_and_nothing_else
      BAD_STRINGS.map { it.sub("X", "snippet") }
        .each do |line|
        assert_error(
          "alibi \"a\": give the `snippet` node one string argument and nothing else",
          alibi(%(#{line}\n  reason "r"))
        )
      end
    end

    def test_a_reason_is_one_string_and_nothing_else
      [%(reason "a" "b"), "reason #true", %(reason (t)"a")].each do |line|
        assert_error(
          "alibi \"a\": give the `reason` node one string argument and nothing else",
          alibi(%(snippet "x"\n  #{line}))
        )
      end
    end

    def test_an_occurrence_is_one_integer
      BAD_INTEGERS.each do |line|
        assert_error(
          "alibi \"a\": give the `occurrence` node one integer argument and nothing else",
          alibi("#{BODY}  #{line}")
        )
      end
    end

    def test_an_occurrence_below_one_is_an_error
      [0, -1].each do |number|
        alibi = AlibiIds.called("x", path: "a", occurrence: number)
        message = "#{alibi} has occurrence #{number}: count the matches in its snippet from 1"

        assert_error(message, alibi("#{BODY}  occurrence #{number}"))
      end
    end

    def test_an_empty_snippet_names_the_alibi
      message = %(alibi "a": an empty snippet: copy into it the lines that hold the alibi's match)

      assert_error(message, alibi(%(snippet ""\n  reason "r")))
    end

    def test_a_blank_reason_is_an_error
      assert_error("#{AlibiIds.called('x', path: 'a')} #{BLANK}", alibi(%(snippet "x"\n  reason "  \\n  ")))
    end

    def test_two_alibis_with_one_reason_are_an_error
      first = %(alibi "a" {\n#{OTHERS}  snippet "x"\n  reason "Same\\nwords."\n}\n)
      second = %(alibi "b" {\n#{OTHERS}  snippet "y"\n  reason "Same   words."\n}\n)

      assert_error(SHARED, SealedText.nodes("#{HEAD}#{first}#{second}"))
    end
  end
end
