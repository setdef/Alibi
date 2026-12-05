# frozen_string_literal: true

require "memory_project"
require "test_helper"

# One alibi file and its project, for the one alibi that alibi add is to write: the match an address picks, and the check
# of the alibi file with the new alibi, which has to excuse that match.
class ExcusingTest < Minitest::Test
  ANSWERS = { tried: "Tried.", evidence: "Issue #1.", unfixable: "Fixed.", reason: "Because." }.freeze
  private_constant(:ANSWERS)

  def test_picks_the_match_an_address_names
    match = excusing.match(Alibi::MatchAddress.new("lib/a.rb:2"))

    assert_equal("lib/a.rb:2:5", match.address)
  end

  def test_gives_the_matches_that_have_no_alibi_in_the_order_of_the_check
    assert_equal(%w[lib/a.rb:1:5 lib/a.rb:2:5], excusing.unexcused.map { |match, _left| match.address })
  end

  def test_gives_none_of_the_matches_that_an_alibi_excuses
    excusing = excusing()
    match = excusing.match(Alibi::MatchAddress.new("lib/a.rb:2"))
    added = excusing.added(alibi("y # TODO"), match)
    after = Alibi::Excusing.new(added, MemoryProject.new(["lib/a.rb", "x # TODO\ny # TODO\n"]), "todo.kdl")

    assert_equal(["lib/a.rb:1:5"], after.unexcused.map { |other, _left| other.address })
  end

  def test_gives_the_alibi_file_with_an_alibi_that_excuses_the_match
    excusing = excusing()
    match = excusing.match(Alibi::MatchAddress.new("lib/a.rb:2"))

    assert_equal(1, excusing.added(alibi("y # TODO"), match).listed.size)
  end

  def test_refuses_an_alibi_that_does_not_excuse_the_match_so_that_nothing_is_written
    excusing = excusing()
    match = excusing.match(Alibi::MatchAddress.new("lib/a.rb:2"))
    error = assert_raises(Alibi::Error) { excusing.added(alibi("x # TODO"), match) }

    assert_equal(
      "the alibi that alibi add made for lib/a.rb:2:5 doesn't excuse it, so nothing was written: report this at " \
        "https://github.com/setdef/Alibi/issues, with the alibi file and the file of the match",
      error.message
    )
  end

  private def excusing
    alibi_file = Alibi::AlibiFile.new(
      glob: Alibi::Glob.new("lib/**/*.rb"), pattern: Alibi::Pattern.new("TODO"), about: "Every TODO waits on someone."
    )
    Alibi::Excusing.new(alibi_file, MemoryProject.new(["lib/a.rb", "x # TODO\ny # TODO\n"]), "todo.kdl")
  end

  private def alibi(snippet)
    Alibi::AlibiFile::Alibi.new(path: "lib/a.rb", snippet: Alibi::Snippet.new(snippet), answers: ANSWERS)
  end
end
