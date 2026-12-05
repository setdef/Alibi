# frozen_string_literal: true

require "test_helper"

# What a failed check says to do about the matches with no alibi, for the alibi file it checked.
class AdviceTest < Minitest::Test
  def test_for_an_alibi_file_that_alibi_wrote_names_alibi_add_after_fixing_the_code
    sealed = Alibi::AlibiFile.new(glob: Alibi::Glob.new("**/*"), pattern: Alibi::Pattern.new("x"), about: "Bans x.")

    assert_equal(
      "fix the code, or run alibi add todos.kdl PATH:LINE for each match with no alibi",
      Alibi::Advice.new(sealed, "todos.kdl").to_s
    )
  end

  def test_names_the_alibi_file_as_a_shell_reads_it
    sealed = Alibi::AlibiFile.new(glob: Alibi::Glob.new("**/*"), pattern: Alibi::Pattern.new("x"), about: "Bans x.")

    assert_includes(Alibi::Advice.new(sealed, "-a.kdl").to_s, "run alibi add ./-a.kdl PATH:LINE")
  end

  def test_for_an_alibi_file_written_by_hand_says_to_write_an_alibi
    by_hand = Alibi::AlibiFile.new(glob: Alibi::Glob.new("**/*"), pattern: Alibi::Pattern.new("x"))

    assert_equal(
      "fix the code, or write an alibi for each match with no alibi",
      Alibi::Advice.new(by_hand, "todos.kdl").to_s
    )
  end

  def test_for_a_stale_alibi_in_an_alibi_file_that_alibi_wrote_names_alibi_remove_then_alibi_add
    assert_equal(
      "run alibi remove todos.kdl b819d75, and, if its match is still there, alibi add todos.kdl PATH:LINE for it",
      Alibi::Advice.new(sealed, "todos.kdl").stale("b819d75")
    )
  end

  def test_names_the_alibi_file_in_the_advice_for_a_stale_alibi_as_a_shell_reads_it
    advice = Alibi::Advice.new(sealed, "-a.kdl").stale("b819d75")

    assert_includes(advice, "run alibi remove ./-a.kdl b819d75, ")
    assert_includes(advice, "alibi add ./-a.kdl PATH:LINE")
  end

  def test_for_a_stale_alibi_in_an_alibi_file_written_by_hand_says_to_remove_it_or_bring_it_up_to_date
    assert_equal(
      "remove it, or bring its path and snippet up to date",
      Alibi::Advice.new(by_hand, "todos.kdl").stale("b819d75")
    )
  end

  def test_for_a_stale_alibi_when_the_check_has_no_name_for_the_alibi_file_says_what_it_says_for_one_written_by_hand
    assert_equal(
      "remove it, or bring its path and snippet up to date",
      Alibi::Advice.new(sealed, nil).stale("b819d75")
    )
  end

  def test_gives_the_command_line_that_lists_an_alibi_by_the_digits_of_its_id
    assert_equal("alibi list todos.kdl --id b819d75", Alibi::Advice.new(sealed, "todos.kdl").listing("b819d75").to_s)
  end

  def test_gives_no_command_line_when_the_check_has_no_name_for_the_alibi_file
    assert_nil(Alibi::Advice.new(sealed, nil).listing("b819d75"))
  end

  private def sealed
    Alibi::AlibiFile.new(glob: Alibi::Glob.new("**/*"), pattern: Alibi::Pattern.new("x"), about: "Bans x.")
  end

  private def by_hand
    Alibi::AlibiFile.new(glob: Alibi::Glob.new("**/*"), pattern: Alibi::Pattern.new("x"))
  end
end
