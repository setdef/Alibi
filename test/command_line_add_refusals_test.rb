# frozen_string_literal: true

require "add_fixtures"

# What `alibi add` refuses, each before it asks anything and with nothing written: an alibi file it can't change, a
# command line it can't use, and a match address that names no match it can excuse.
class CommandLineAddRefusalsTest < Minitest::Test
  include AddFixtures

  HINT = "alibi: run alibi add --help to see how to use alibi add\n"
  private_constant(:HINT)

  def test_an_alibi_file_that_does_not_exist_is_refused_with_the_command_that_writes_one
    assert_equal(2, run_with("add", "none.kdl", "lib/a.rb:1"))
    assert_equal(
      "alibi: none.kdl doesn't exist: write it first with alibi init none.kdl --files GLOB --pattern REGEX\n",
      @err.string
    )
    refute_path_exists(File.join(@folder, "none.kdl"))
  end

  def test_an_alibi_file_written_by_hand_is_refused_and_left_as_it_is
    write("hand.kdl", %(files "lib/**/*.rb"\npattern "TODO"\n))

    assert_equal(2, run_with("add", "hand.kdl", "lib/a.rb:1", *answer_flags))
    assert_equal(
      "alibi: hand.kdl was written by hand, and Alibi changes only an alibi file that alibi init wrote, " \
        "sealed: write a new one with alibi init, and add each alibi to it with alibi add\n",
      @err.string
    )
    assert_equal(%(files "lib/**/*.rb"\npattern "TODO"\n), written("hand.kdl"))
  end

  def test_an_alibi_file_that_something_other_than_alibi_changed_is_refused_as_a_check_refuses_it
    write("todo.kdl", written.sub("Every TODO", "Each TODO"))

    assert_equal(2, run_with("add", "todo.kdl", "lib/a.rb:1"))
    assert_match(/\Aalibi: todo\.kdl: the seal doesn't match the text above it: /, @err.string)
  end

  def test_a_match_address_that_is_not_one_is_refused_with_the_hint
    assert_equal(2, run_with("add", "todo.kdl", "lib/a.rb"))
    assert_equal(
      "alibi: lib/a.rb isn't a match address: write the path and the line where the match starts, as the check " \
        "prints them, such as lib/invoice.rb:2, and its column after another colon when several start on that line\n" \
        "#{HINT}",
      @err.string
    )
  end

  def test_an_alibi_file_with_no_match_address_is_refused_saying_to_name_the_match
    assert_equal(2, run_with("add", "todo.kdl"))
    assert_equal(
      "alibi: alibi add needs the match to write an alibi for: write alibi add todo.kdl PATH:LINE, with the path " \
        "and the line that alibi todo.kdl prints for the match\n#{HINT}",
      @err.string
    )
  end

  def test_a_command_line_with_no_alibi_file_is_refused_saying_what_to_write
    assert_equal(2, run_with("add", "--no-input"))
    assert_equal(
      "alibi: alibi add needs the alibi file and the match to write an alibi for: write alibi add FILE.kdl " \
        "PATH:LINE\n#{HINT}",
      @err.string
    )
  end

  def test_a_bare_add_prints_the_help_of_add_and_nothing_else
    assert_equal(2, run_with("add"))
    assert_match(/\AWrite an alibi for one match/, @err.string)
    refute_includes(@err.string, "alibi:")
  end

  def test_an_answer_flag_given_twice_is_refused
    assert_equal(2, run_with("add", "todo.kdl", "lib/a.rb:1", "--tried-file", "a.txt", "--tried-file", "b.txt"))
    assert_operator(@err.string, :end_with?, HINT)
  end
end
