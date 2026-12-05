# frozen_string_literal: true

require "test_helper"

# What alibi add checks before it writes: that the alibi file with the new alibi excuses the match with one alibi, and
# that every other alibi has the verdict it had.
class AdditionTest < Minitest::Test
  FILE = Alibi::ProjectFile.new("lib/a.rb", "x # TODO\ny # TODO\nz # TODO\n")
  X, Y, Z = FILE.matches(/TODO/)
  ISSUES = "nothing was written: report this at https://github.com/setdef/Alibi/issues, with the alibi file and the " \
    "file of the match"
  private_constant(:FILE, :X, :Y, :Z, :ISSUES)

  def test_passes_when_the_match_has_one_alibi_and_the_rest_is_as_it_was
    before = verdict(excused: { Y => ["y"] }, failures: ["stale"])
    after = verdict(excused: { X => ["x"], Y => ["y"] }, failures: ["stale"])

    assert_nil(addition.check(before, after))
  end

  def test_refuses_when_the_match_has_no_alibi_after
    error = assert_raises(Alibi::Error) { addition.check(verdict, verdict) }

    assert_equal("the alibi that alibi add made for lib/a.rb:1:5 doesn't excuse it, so #{ISSUES}", error.message)
  end

  def test_refuses_when_the_match_is_gone_after
    gone = Alibi::Verdict.new(paths: ["lib/a.rb"], matches: [Y, Z])

    assert_raises(Alibi::Error) { addition.check(verdict, gone) }
  end

  def test_refuses_when_the_match_has_two_alibis_after
    after = verdict(excused: { X => %w[x w] })

    assert_raises(Alibi::Error) { addition.check(verdict, after) }
  end

  def test_refuses_when_another_alibi_fails_that_did_not
    after = verdict(excused: { X => ["x"] }, failures: ["stale"])
    error = assert_raises(Alibi::Error) { addition.check(verdict, after) }

    assert_equal(
      "the alibi that alibi add made for lib/a.rb:1:5 changes what the other alibis excuse, so #{ISSUES}",
      error.message
    )
  end

  def test_refuses_when_another_match_loses_its_alibi_or_gains_one
    before = verdict(excused: { Y => ["y"] })

    assert_raises(Alibi::Error) { addition.check(before, verdict(excused: { X => ["x"] })) }
    assert_raises(Alibi::Error) { addition.check(before, verdict(excused: { X => ["x"], Y => %w[y x] })) }
  end

  # The addition of an alibi for X, whose check compares the verdicts it is given.
  private def addition
    alibi = Alibi::AlibiFile::Alibi.new(
      path: "lib/a.rb",
      snippet: Alibi::Snippet.new("x # TODO"),
      answers: { tried: "Tried.", evidence: "Issue #1.", unfixable: "Fixed.", reason: "Because." }
    )
    about = "Every TODO waits on someone."
    alibi_file = Alibi::AlibiFile.new(glob: Alibi::Glob.new("lib/**/*.rb"), pattern: Alibi::Pattern.new("TODO"), about:)
    Alibi::Addition.new(alibi_file, alibi, X, "todo.kdl")
  end

  private def verdict(excused: {}, failures: [])
    Alibi::Verdict.new(paths: ["lib/a.rb"], matches: [X, Y, Z], excused:, failures:)
  end
end
