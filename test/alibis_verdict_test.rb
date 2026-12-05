# frozen_string_literal: true

require "test_helper"

# The verdict that an alibi file's alibis reach on the files a glob matched and the matches in them.
class AlibisVerdictTest < Minitest::Test
  ANSWERS = { tried: "A.", evidence: "B.", unfixable: "C.", reason: "D." }.freeze
  PATH = "lib/a.rb"
  private_constant(:ANSWERS, :PATH)

  def test_passes_when_the_one_alibi_excuses_the_one_match
    assert_predicate(verdict([alibi("x # TODO")]), :passed?)
  end

  def test_fails_a_match_with_no_alibi
    assert_equal(["lib/a.rb:1: x # TODO"], verdict([]).map(&:to_s))
  end

  def test_names_the_alibi_file_in_the_line_about_an_alibi_that_excuses_nothing
    line = verdict([alibi("x # TODO"), alibi("gone", reason: "E.")], name: "todo.kdl").map(&:to_s).last

    assert_match(/matches nothing: .*; to see it, run alibi list todo\.kdl --id [0-9a-f]{7}\z/, line)
  end

  private def verdict(alibis, name: nil)
    file = Alibi::ProjectFile.new(PATH, "x # TODO\n")
    matches = [[PATH, file.matches(/TODO/)]].to_h
    by_hand = Alibi::AlibiFile.new(glob: Alibi::Glob.new(PATH), pattern: Alibi::Pattern.new("TODO"))
    excuses = Alibi::Excuses.new(Alibi::Advice.new(by_hand, name))
    Alibi::AlibiFile::Alibis.new(alibis).verdict([[PATH, file]].to_h, matches, excuses)
  end

  private def alibi(snippet, reason: ANSWERS[:reason])
    Alibi::AlibiFile::Alibi.new(path: PATH, snippet: Alibi::Snippet.new(snippet), answers: ANSWERS.merge(reason:))
  end
end
