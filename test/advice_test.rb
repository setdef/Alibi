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
end
