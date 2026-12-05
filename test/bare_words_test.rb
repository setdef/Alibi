# frozen_string_literal: true

require "test_helper"

# The words of a command line that could be the name of a command, and so are never an alibi file.
class BareWordsTest < Minitest::Test
  def test_a_word_with_a_dot_or_a_slash_is_no_bare_word
    assert_silent { Alibi::BareWords.new(["a.kdl", ".config/alibi/x", "dir/x", "./unsafe", "list.kdl"]).refuse }
  end

  def test_no_word_at_all_is_refused_by_nothing
    assert_silent { Alibi::BareWords.new([]).refuse }
  end

  def test_a_word_with_neither_is_refused_with_how_to_write_a_file_of_that_name
    error = assert_raises(Alibi::UsageError) { Alibi::BareWords.new(["a.kdl", "unsafe"]).refuse }

    assert_equal("unsafe isn't an Alibi command: to check a file of that name, write ./unsafe", error.message)
  end

  def test_the_name_of_a_command_is_refused_as_a_command_in_the_wrong_place
    Alibi::ParsedCommandLine::COMMANDS.each do |command|
      error = assert_raises(Alibi::UsageError) { Alibi::BareWords.new([command]).refuse }

      assert_equal(
        "#{command} is a command only as the first argument: to check a file of that name, write ./#{command}",
        error.message
      )
    end
  end

  def test_the_first_bare_word_is_the_one_refused
    error = assert_raises(Alibi::UsageError) { Alibi::BareWords.new(%w[one two]).refuse }

    assert_includes(error.message, "one isn't")
  end
end
