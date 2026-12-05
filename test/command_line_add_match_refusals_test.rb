# frozen_string_literal: true

require "add_fixtures"

# What `alibi add` refuses in the match it is to excuse and the alibi it would write, each with nothing written.
class CommandLineAddMatchRefusalsTest < Minitest::Test
  include AddFixtures

  def test_a_line_where_no_match_starts_is_refused_before_anything_is_asked
    launch = RecordingLaunch.new

    assert_equal(2, run_with("add", "todo.kdl", "lib/a.rb:2", terminal: true, launch:))
    assert_equal(
      "alibi: no match starts on lib/a.rb:2: run alibi todo.kdl to see where each match with no alibi starts\n",
      @err.string
    )
    assert_empty(launch.started)
  end

  def test_a_line_where_several_matches_start_is_refused_with_the_address_of_each
    assert_equal(2, run_with("add", "todo.kdl", "lib/a.rb:5"))
    assert_equal(
      "alibi: several matches start on lib/a.rb:5, at lib/a.rb:5:11 and lib/a.rb:5:18: name the one you mean with " \
        "its column\n",
      @err.string
    )
  end

  def test_a_match_that_an_alibi_excuses_already_is_refused_with_the_alibi
    add
    @err.truncate(0)
    @err.rewind

    assert_equal(2, add)
    assert_equal(
      "alibi: the match at lib/a.rb:1 has an alibi already, the alibi #{AlibiIds.id(SNIPPET)} for " \
        "\"#{SNIPPET}\" on line 1: run alibi list todo.kdl to read it\n",
      @err.string
    )
  end

  def test_an_alibi_file_that_changes_while_the_questions_are_asked_is_left_as_it_is
    launch = RecordingLaunch.new do |path|
      write("todo.kdl", "#{written}\n") if File.basename(path) == "reason.txt"
      File.write(path, "Because.\n")
    end
    flags = answer_flags(ANSWERS.except(:reason))

    assert_equal(2, run_with("add", "todo.kdl", "lib/a.rb:1", *flags, terminal: true, launch:))
    assert_equal(
      "alibi: todo.kdl changed since Alibi read it, so nothing was written: run the command again\n",
      @err.string
    )
  end

  def test_an_alibi_whose_reason_another_has_is_refused_with_nothing_written
    add
    before = written

    assert_equal(2, add("lib/a.rb:5:11"))
    assert_includes(@err.string, "share a reason")
    assert_equal(before, written)
  end

  def test_a_match_that_ends_on_a_blank_line_that_no_text_follows_is_refused_before_anything_is_asked
    @projects = MemoryProject.new(["lib/a.rb", "x # TODO\n\n"])
    file = Alibi::AlibiFile.new(
      glob: Alibi::Glob.new("lib/**/*.rb"), pattern: Alibi::Pattern.new("TODO\\n\\n"), about: ABOUT
    )
    write("blank.kdl", Alibi::Formats.one.write(file))
    launch = RecordingLaunch.new

    assert_equal(2, run_with("add", "blank.kdl", "lib/a.rb:1", terminal: true, launch:))
    assert_includes(@err.string, "no alibi can excuse the match that ends on a blank line")
    assert_empty(launch.started)
  end
end
