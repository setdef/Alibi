# frozen_string_literal: true

require "alibi_ids"
require "memory_project"
require "test_helper"

# Which alibis of an alibi file a check calls stale: the ones that match nothing.
class AlibiFileStaleTest < Minitest::Test
  ANSWERS = { tried: "A.", evidence: "B.", unfixable: "C." }.freeze
  CODE = "def total(lines) # TODO\n  lines.sum\nend\n\ndef tax # TODO # TODO\nend\n\ndef dup # TODO\ndef dup # TODO\n"
  private_constant(:ANSWERS, :CODE)

  def test_an_alibi_whose_snippet_occurs_nowhere_in_its_file_is_stale
    gone = alibi("lib/a.rb", "def total(lines, rate) # TODO")

    assert_equal(Set.new([gone.id]), stale(gone, alibi("lib/a.rb", "def total(lines) # TODO")))
  end

  def test_an_alibi_for_a_file_the_glob_does_not_match_is_stale
    outside = alibi("test/a.rb", "# TODO")

    assert_equal(Set.new([outside.id]), stale(outside))
  end

  def test_an_alibi_for_a_file_that_does_not_exist_is_stale
    missing = alibi("lib/missing.rb", "def total(lines) # TODO")

    assert_equal(Set.new([missing.id]), stale(missing))
  end

  def test_an_alibi_that_excuses_its_match_is_not_stale
    assert_empty(stale(alibi("lib/a.rb", "def total(lines) # TODO")))
  end

  def test_an_ambiguous_alibi_is_not_stale_since_its_snippet_occurs
    assert_empty(stale(alibi("lib/a.rb", "def dup # TODO")))
  end

  def test_an_alibi_whose_snippet_holds_no_match_or_several_is_not_stale_since_its_snippet_occurs
    assert_empty(stale(alibi("lib/a.rb", "  lines.sum"), alibi("lib/a.rb", "def tax # TODO # TODO", reason: "Two.")))
  end

  def test_alibis_that_share_an_id_are_stale_together_as_one_id
    twin = [alibi("lib/a.rb", "gone"), alibi("lib/a.rb", "gone", reason: "Another.")]

    assert_equal(Set.new([twin.first.id]), stale(*twin))
  end

  def test_the_line_about_a_stale_alibi_in_an_alibi_file_that_alibi_wrote_says_to_run_alibi_remove_and_then_alibi_add
    id = AlibiIds.id("gone")

    assert_equal(
      "lib/a.rb: #{AlibiIds.called('gone')} matches nothing: run alibi remove todo.kdl #{id}, and, if its match is " \
        "still there, alibi add todo.kdl PATH:LINE for it; to see it, run alibi list todo.kdl --id #{id}",
      check(alibi("lib/a.rb", "gone")).to_a.last.to_s
    )
  end

  def test_the_line_about_a_stale_alibi_in_an_alibi_file_written_by_hand_says_to_remove_it_or_bring_it_up_to_date
    id = AlibiIds.id("gone")

    assert_equal(
      "lib/a.rb: #{AlibiIds.called('gone')} matches nothing: remove it, or bring its path and snippet up to date; " \
        "to see it, run alibi list todo.kdl --id #{id}",
      check(alibi("lib/a.rb", "gone"), about: nil).to_a.last.to_s
    )
  end

  private def stale(*alibis)
    check(*alibis).stale
  end

  private def check(*alibis, about: "Every TODO waits.")
    file = Alibi::AlibiFile.new(
      glob: Alibi::Glob.new("lib/**/*.rb"), pattern: Alibi::Pattern.new("TODO"), alibis:, about:
    )
    file.check(MemoryProject.new(["lib/a.rb", CODE], ["test/a.rb", "# TODO\n"]), name: "todo.kdl")
  end

  private def alibi(path, snippet, reason: "Why #{snippet}.")
    Alibi::AlibiFile::Alibi.new(path:, snippet: Alibi::Snippet.new(snippet), answers: ANSWERS.merge(reason:))
  end
end
