# frozen_string_literal: true

require "alibi_ids"
require "alibi_source"
require "memory_project"
require "sealed_text"
require "test_helper"

module Alibi
  class AlibiFileAlibisTest < Minitest::Test
    include(SealedText)

    include AlibiSource

    CODE = "def a\n  x # TODO\nend\n\ndef b\n  y # TODO # TODO\nend\n"
    EXCUSING_ONE = <<~KDL
      alibi "lib/a.rb" {
        snippet #"""
          def a
            x # TODO
          """#
        reason """
          Waits on #12, which
          ships in 2027.
          """
      }
    KDL
    EXCUSING_ALL = <<~KDL
      alibi "lib/a.rb" {
        snippet "x # TODO"
        reason "One."
      }
      alibi "lib/a.rb" {
        snippet "y # TODO # TODO"
        reason "Two."
        occurrence 1
      }
      alibi "lib/a.rb" {
        snippet "y # TODO # TODO"
        reason "Three."
        occurrence 2
      }
    KDL
    STALE = "matches nothing: remove it, or bring its path and snippet up to date"
    private_constant(:CODE, :EXCUSING_ONE, :EXCUSING_ALL, :STALE)

    def test_an_alibi_excuses_the_match_in_its_snippet
      verdict = check(EXCUSING_ONE)

      assert_equal(["lib/a.rb:6:   y # TODO # TODO"] * 2, verdict.map(&:to_s))
      assert_equal(3, verdict.matches_found)
    end

    def test_alibis_that_excuse_every_match_pass
      verdict = check(EXCUSING_ALL)

      assert_predicate(verdict, :passed?)
      assert_equal(3, verdict.matches_found)
    end

    def test_a_snippet_and_a_reason_take_any_kdl_string_form
      ['"x # TODO"', '#"x # TODO"#', %("""\n    x # TODO\n    """), %(#"""\n    x # TODO\n    """#)].each do |form|
        verdict = check(%(alibi "lib/a.rb" {\n  snippet #{form}\n  reason #{form}\n}\n), code: "x # TODO\n")

        assert_predicate(verdict, :passed?, form)
      end
    end

    def test_says_what_each_alibi_that_excuses_no_match_needs_in_the_order_the_file_lists_them
      first = %(alibi "lib/b.rb" {\n  snippet "p"\n  reason "A."\n}\n)
      source = "#{first}alibi \"lib/a.rb\" {\n  snippet \"q\"\n  reason \"B.\"\n}\n"

      assert_equal(
        ["lib/b.rb: #{AlibiIds.called('p', path: 'lib/b.rb')} #{STALE}", "lib/a.rb: #{AlibiIds.called('q')} #{STALE}"],
        check(source).map(&:to_s).last(2)
      )
    end

    private def check(alibis, code: CODE)
      AlibiFile.parse(sealed("#{HEAD}#{alibis}")).check(MemoryProject.new(["lib/a.rb", code]))
    end
  end
end
