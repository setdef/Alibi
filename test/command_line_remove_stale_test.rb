# frozen_string_literal: true

require "remove_fixtures"

# `alibi remove FILE --stale`, which takes out every alibi that matches nothing, as a check finds them.
class CommandLineRemoveStaleTest < Minitest::Test
  include RemoveFixtures

  GONE = "def gone # TODO"
  OUTSIDE = "# TODO"
  private_constant(:GONE, :OUTSIDE)

  def setup
    super
    write("todo.kdl", Alibi::Formats.one.write(alibi_file(*alibis, *stale)))
  end

  def test_takes_out_every_alibi_that_matches_nothing_and_leaves_the_others_in_their_order
    assert_equal(0, remove("--stale"))
    assert_equal(Alibi::Formats.one.write(alibi_file(*alibis)), written)
    assert_empty(@err.string)
  end

  def test_says_which_alibis_it_removed_by_their_ids_and_that_they_were_stale
    remove("--stale")

    assert_equal(
      "removed the stale alibis #{AlibiIds.id(GONE)} and #{AlibiIds.id(OUTSIDE, path: 'test/a.rb')} " \
        "from todo.kdl; to check it, run alibi todo.kdl\n",
      @out.string
    )
  end

  def test_says_one_stale_alibi_as_one
    write("todo.kdl", Alibi::Formats.one.write(alibi_file(*alibis, stale.first)))
    remove("--stale")

    assert_equal(
      "removed the stale alibi #{AlibiIds.id(GONE)} from todo.kdl; to check it, run alibi todo.kdl\n",
      @out.string
    )
  end

  def test_takes_out_every_alibi_that_shares_the_id_of_a_stale_alibi_and_says_so
    write("todo.kdl", Alibi::Formats.one.write(alibi_file(stale.first, stale_twin)))
    remove("--stale")

    assert_equal(
      "removed the stale alibi #{AlibiIds.id(GONE)} (2 alibis share it, so all of them are removed) " \
        "from todo.kdl; to check it, run alibi todo.kdl\n",
      @out.string
    )
  end

  def test_the_alibi_file_it_wrote_passes_a_check
    remove("--stale")

    assert_equal(0, run_with("todo.kdl"))
  end

  def test_the_check_of_the_alibi_file_it_wrote_tells_each_stale_alibi_to_run_alibi_remove_and_then_alibi_add
    id = AlibiIds.id(GONE)

    assert_equal(1, run_with("todo.kdl"))
    assert_includes(
      @out.string.lines,
      "lib/a.rb: #{AlibiIds.called(GONE)} matches nothing: run alibi remove todo.kdl #{id}, and, if its match is " \
        "still there, alibi add todo.kdl PATH:LINE for it; to see it, run alibi list todo.kdl --id #{id}\n"
    )
  end

  def test_is_refused_when_no_alibi_is_stale_and_nothing_is_written
    write("todo.kdl", Alibi::Formats.one.write(alibi_file(*alibis)))
    before = written

    assert_equal(2, remove("--stale"))
    assert_equal(
      "alibi: no alibi in todo.kdl is stale, so nothing was removed: run alibi todo.kdl to see what the check finds\n",
      @err.string
    )
    assert_equal(before, written)
  end

  def test_is_refused_with_the_checks_words_when_the_glob_matches_no_file_of_the_project
    @projects = MemoryProject.new(["docs/a.md", "x\n"])
    before = written

    assert_equal(2, remove("--stale"))
    assert_equal(
      "alibi: the glob \"lib/**/*.rb\" matches no file under the folder where Alibi runs: " \
        "run Alibi at the top of the project if this folder isn't it, delete the alibi file if the project " \
        "no longer has such files, or, if they moved, write a new alibi file for them with alibi init\n",
      @err.string
    )
    assert_equal(before, written)
  end

  def test_an_alibi_file_written_by_hand_is_refused_as_it_is_without_stale
    write("hand.kdl", %(files "lib/**/*.rb"\npattern "TODO"\n))

    assert_equal(2, run_with("remove", "hand.kdl", "--stale"))
    assert_match(/\Aalibi: hand\.kdl: was written by hand, and Alibi reads only /, @err.string)
  end

  # An alibi for a snippet that occurs nowhere, and one for a file that the glob doesn't match.
  private def stale
    [
      alibi(GONE, answers: ANSWERS.merge(reason: "Gone.")),
      Alibi::AlibiFile::Alibi.new(
        path: "test/a.rb", snippet: Alibi::Snippet.new(OUTSIDE), answers: ANSWERS.merge(reason: "Outside.")
      ),
    ]
  end

  private def stale_twin
    alibi(GONE, answers: ANSWERS.merge(reason: "Gone, again."))
  end
end
