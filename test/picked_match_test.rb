# frozen_string_literal: true

require "test_helper"

# The match that a match address picks among a verdict's matches, and what is wrong when it picks none.
class PickedMatchTest < Minitest::Test
  FILE = Alibi::ProjectFile.new("lib/a.rb", "x # TODO\ny # TODO # TODO\nz # DONE\n")
  MATCHES = FILE.matches(/TODO/)
  private_constant(:FILE, :MATCHES)

  def test_names_the_match_that_starts_on_its_line
    assert_same(MATCHES.first, pick("lib/a.rb:1"))
  end

  def test_names_the_match_that_starts_at_its_column_among_several_on_its_line
    assert_same(MATCHES.last, pick("lib/a.rb:2:12"))
  end

  def test_a_line_where_no_match_starts_is_an_error_that_says_how_to_see_where_matches_start
    error = assert_raises(Alibi::Error) { pick("lib/a.rb:3") }

    assert_equal(
      "no match starts on lib/a.rb:3: run alibi a.kdl to see where each match with no alibi starts",
      error.message
    )
  end

  def test_a_path_where_no_match_starts_is_the_same_error
    assert_raises(Alibi::Error) { pick("lib/b.rb:1") }
  end

  def test_a_line_where_several_matches_start_is_an_error_that_gives_the_address_of_each
    error = assert_raises(Alibi::Error) { pick("lib/a.rb:2") }

    assert_equal(
      "several matches start on lib/a.rb:2, at lib/a.rb:2:5 and lib/a.rb:2:12: name the one you mean with its column",
      error.message
    )
  end

  def test_a_column_where_no_match_starts_is_an_error_that_gives_the_columns_where_they_do
    error = assert_raises(Alibi::Error) { pick("lib/a.rb:2:4") }

    assert_equal(
      "no match starts at lib/a.rb:2:4: the matches on lib/a.rb:2 start at lib/a.rb:2:5 and lib/a.rb:2:12",
      error.message
    )
  end

  def test_a_match_that_an_alibi_excuses_already_is_an_error_that_names_the_alibi
    verdict = Alibi::Verdict.new(paths: ["lib/a.rb"], matches: MATCHES, excused: { MATCHES.first => ["the alibi 0a1"] })
    error = assert_raises(Alibi::Error) { Alibi::PickedMatch.new(Alibi::MatchAddress.new("lib/a.rb:1"), "a.kdl").in(verdict) }

    assert_equal(
      "the match at lib/a.rb:1 has an alibi already, the alibi 0a1: run alibi list a.kdl to read it",
      error.message
    )
  end

  def test_the_command_line_names_the_alibi_file_as_a_shell_reads_it
    error = assert_raises(Alibi::Error) { pick("lib/a.rb:3", name: "unsafe") }

    assert_includes(error.message, "run alibi ./unsafe to see")
  end

  private def pick(text, name: "a.kdl")
    verdict = Alibi::Verdict.new(paths: ["lib/a.rb"], matches: MATCHES)
    Alibi::PickedMatch.new(Alibi::MatchAddress.new(text), name).in(verdict)
  end
end
