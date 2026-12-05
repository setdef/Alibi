# frozen_string_literal: true

require "add_walk_fixtures"

# `alibi add FILE`, with no match address: at a terminal it walks each match that has no alibi, asking the questions of
# `alibi add` for each and writing each alibi as soon as its four answers are in.
class CommandLineAddWalkTest < Minitest::Test
  include AddWalkFixtures

  def test_writes_an_alibi_for_each_match_in_the_order_of_the_check
    assert_equal(0, walk(launch: editor_writing(*texts(1), *texts(2), *texts(3))))
    assert_equal(written_for(1, 2, 3), written)
    assert_empty(@err.string)
  end

  def test_shows_each_match_and_how_many_are_left_and_says_what_it_wrote_for_it
    walk(launch: editor_writing(*texts(1), *texts(2), *texts(3)))

    assert_equal(shown_walk, @out.string)
  end

  def test_shows_each_match_in_the_editors_file_of_each_of_its_questions
    launch = editor_writing(*texts(1), *texts(2), *texts(3))
    walk(launch:)
    shown = launch.seen.map { |seen| seen.lines[1] }

    assert_equal([*(["# lib/a.rb:1: #{SNIPPET}\n"] * 4), *(["# lib/a.rb:5: #{TAX}\n"] * 8)], shown)
  end

  def test_asks_each_question_for_each_match_in_the_editor_in_turn
    launch = editor_writing(*texts(1), *texts(2), *texts(3))
    walk(launch:)

    assert_equal(%w[tried evidence unfixable reason] * 3, edited(launch))
  end

  def test_leaves_a_match_whose_answer_has_nothing_in_it_for_a_fix_of_the_code_and_goes_on
    assert_equal(0, walk(launch: editor_writing(*texts(1), "", *texts(3))))
    assert_equal(written_for(1, 3), written)
  end

  def test_says_which_match_it_left_and_how_many_in_the_end
    walk(launch: editor_writing(*texts(1), "", *texts(3)))

    assert_includes(
      @out.string,
      "nothing was written for lib/a.rb:5:11: an answer had nothing in it, so the match is left for a fix of the code\n"
    )
    assert_operator(@out.string, :end_with?, "wrote 2 alibis and left 1 match for a fix of the code; #{FINISH}")
  end

  def test_a_match_that_is_left_asks_none_of_its_other_questions
    launch = editor_writing(*texts(1)[0, 3], "", *texts(2), *texts(3))
    walk(launch:)

    assert_equal(%w[tried evidence unfixable reason] * 3, edited(launch))
  end

  def test_leaves_every_match_when_each_first_answer_is_empty_and_writes_nothing
    before = written

    assert_equal(0, walk)
    assert_equal(before, written)
  end

  def test_says_how_many_it_left_when_it_wrote_no_alibi
    walk

    assert_operator(@out.string, :end_with?, "wrote no alibi and left 3 matches for a fix of the code; #{FINISH}")
  end

  def test_walks_only_the_matches_that_have_no_alibi
    write("todo.kdl", Alibi::Formats.one.write(alibi_file(alibi(SNIPPET))))
    walk(launch: editor_writing(*texts(2), *texts(3)))

    assert_includes(@out.string, "2 matches left; this one starts at lib/a.rb:5:11\n")
    refute_includes(@out.string, "lib/a.rb:1:20")
  end

  def test_says_when_no_match_is_without_an_alibi_and_writes_nothing
    write("todo.kdl", written_for(1, 2, 3))
    before = written

    assert_equal(0, walk)
    assert_equal(before, written)
  end

  def test_says_that_no_match_is_without_an_alibi
    write("todo.kdl", written_for(1, 2, 3))
    walk

    assert_equal("no match is without an alibi in todo.kdl, so nothing was written; #{FINISH}", @out.string)
  end

  def test_shows_a_match_from_a_file_with_control_characters_as_escapes
    @projects = MemoryProject.new(["lib/a.rb", "x # TODO \e]0;pwn\a\u202E\n"])
    walk(launch: editor_writing(*texts(1)))

    assert_equal("lib/a.rb:1: x # TODO \\x1B]0;pwn\\x07\\xE2\\x80\\xAE\n", @out.string.lines.first)
    refute_includes(@out.string, "\e")
  end

  def test_writes_the_name_of_the_alibi_file_for_a_shell_and_as_escapes_in_what_it_says_at_the_end
    name = "my todo\u2066.kdl"
    write(name, written)
    run_with("add", name, terminal: true, launch: editor_writing(*texts(1), *texts(2), *texts(3)))
    said = "wrote 3 alibis; to check it, run alibi #{Alibi::FileWord.new(name)}"

    assert_equal("#{Alibi::Escaped.new(said)}\n", @out.string.lines.last)
  end

  def test_writes_the_name_of_the_alibi_file_for_a_shell_and_as_escapes_when_no_match_is_without_an_alibi
    name = "my todo\u2066.kdl"
    write(name, written_for(1, 2, 3))
    run_with("add", name, terminal: true)
    word = Alibi::FileWord.new(name)
    said = "no match is without an alibi in #{word}, so nothing was written; to check it, run alibi #{word}"

    assert_equal("#{Alibi::Escaped.new(said)}\n", @out.string)
    refute_includes(@out.string, "\u2066")
  end

  # What the walk of the three matches says, as the check names each match and the first of the lines that hold it.
  private def shown_walk
    "lib/a.rb:1: def total(lines) # TODO\n3 matches left; this one starts at lib/a.rb:1:20\n" \
      "added the alibi #{id(1)} for lib/a.rb:1:20 to todo.kdl\n" \
      "lib/a.rb:5: #{TAX}\n2 matches left; this one starts at lib/a.rb:5:11\n" \
      "added the alibi #{id(2)} for lib/a.rb:5:11 to todo.kdl\n" \
      "lib/a.rb:5: #{TAX}\n1 match left; this one starts at lib/a.rb:5:18\n" \
      "added the alibi #{id(3)} for lib/a.rb:5:18 to todo.kdl\n" \
      "wrote 3 alibis; #{FINISH}"
  end
end
