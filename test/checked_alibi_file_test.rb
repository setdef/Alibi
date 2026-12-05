# frozen_string_literal: true

require "alibi_ids"
require "fileutils"
require "memory_project"
require "test_helper"
require "tmpdir"

# One alibi file as read, and the project it is checked against, for the one alibi that alibi add is to write: the match
# an address picks, and the check of the alibi file with the new alibi, which has to excuse that match, and which is
# the check of the alibi file as it is then.
class CheckedAlibiFileTest < Minitest::Test
  ANSWERS = { tried: "Tried.", evidence: "Issue #1.", unfixable: "Fixed.", reason: "Because." }.freeze
  private_constant(:ANSWERS)

  # A project that counts how many times a check asks it for its paths, which each check does once.
  class CountingProject < MemoryProject
    attr_reader(:checks)

    def initialize(*)
      super
      @checks = 0
    end

    def paths
      @checks += 1
      super
    end
  end

  def setup
    @folder = Dir.mktmpdir("alibi-checked-")
    @project = CountingProject.new(["lib/a.rb", "x # TODO\ny # TODO\n"])
    File.binwrite(File.join(@folder, "todo.kdl"), Alibi::Formats.one.write(alibi_file))
  end

  def teardown
    FileUtils.remove_entry(@folder)
  end

  def test_picks_the_match_an_address_names
    match = checked.match(Alibi::MatchAddress.new("lib/a.rb:2"))

    assert_equal("lib/a.rb:2:5", match.address)
  end

  def test_gives_the_matches_that_have_no_alibi_in_the_order_of_the_check
    assert_equal(%w[lib/a.rb:1:5 lib/a.rb:2:5], addresses(checked))
  end

  def test_gives_none_of_the_matches_that_an_alibi_excuses_in_the_checked_alibi_file_that_follows_the_alibi
    checked = checked()
    following = add(checked, "y # TODO", "lib/a.rb:2")

    assert_equal(["lib/a.rb:1:5"], addresses(following))
  end

  def test_checks_the_project_once_for_the_alibi_file_and_once_for_the_alibi_file_with_the_new_alibi_and_no_more
    checked = checked()
    following = add(checked, "y # TODO", "lib/a.rb:2")
    pick(following, "lib/a.rb:1")

    assert_equal(2, @project.checks)
  end

  def test_writes_the_alibi_file_with_the_alibi_whole_before_it_gives_the_checked_alibi_file_that_follows
    checked = checked()
    add(checked, "y # TODO", "lib/a.rb:2")

    assert_equal(Alibi::Formats.one.write(alibi_file(alibi("y # TODO"))), on_disk)
  end

  def test_gives_the_name_of_the_alibi_as_the_alibi_file_with_it_shows_it
    checked = checked()
    addition = checked.addition(Alibi::MatchAddress.new("lib/a.rb:2")) { ANSWERS }

    assert_equal("the alibi #{AlibiIds.id('y # TODO')} for lib/a.rb:2:5 to todo.kdl", addition.said)
  end

  def test_the_checked_alibi_file_that_follows_writes_the_next_alibi_beside_the_first_when_the_file_is_as_it_was_written
    checked = checked()
    following = add(checked, "y # TODO", "lib/a.rb:2")
    add(following, "x # TODO", "lib/a.rb:1", alibi("y # TODO"))

    assert_equal(Alibi::Formats.one.write(alibi_file(alibi("y # TODO"), alibi("x # TODO"))), on_disk)
  end

  def test_the_checked_alibi_file_that_follows_refuses_to_write_when_someone_else_changed_the_file_after_the_write
    checked = checked()
    following = add(checked, "y # TODO", "lib/a.rb:2")
    File.binwrite(File.join(@folder, "todo.kdl"), "someone else's\n")
    error = assert_raises(Alibi::Error) { add(following, "x # TODO", "lib/a.rb:1", alibi("y # TODO")) }

    assert_includes(error.message, "todo.kdl changed since Alibi read it, so nothing was written")
  end

  def test_refuses_an_alibi_that_does_not_excuse_the_match_so_that_nothing_is_written
    checked = checked()
    before = on_disk
    error = assert_raises(Alibi::Error) { add(checked, "x # TODO", "lib/a.rb:2") }

    assert_equal(
      "the alibi that alibi add made for lib/a.rb:2:5 doesn't excuse it, so nothing was written: report this at " \
        "https://github.com/setdef/Alibi/issues, with the alibi file and the file of the match",
      error.message
    )
    assert_equal(before, on_disk)
  end

  private def checked
    Alibi::CheckedAlibiFile.new(Alibi::ExistingFile.read("todo.kdl", folder: @folder), @project, "todo.kdl")
  end

  # Writes the alibi for +snippet+, for the match at +address+, into the alibi file of +checked+, which holds
  # +alibis+, and gives the CheckedAlibiFile of the alibi file as written.
  private def add(checked, snippet, address, *alibis)
    checked.write(Alibi::Addition.new(alibi_file(*alibis), alibi(snippet), pick(checked, address), "todo.kdl"))
  end

  private def pick(checked, address)
    checked.match(Alibi::MatchAddress.new(address))
  end

  private def addresses(checked)
    checked.unexcused.to_enum(:each).map { |match, _left| match.address }
  end

  private def on_disk
    File.binread(File.join(@folder, "todo.kdl"))
  end

  private def alibi_file(*alibis)
    Alibi::AlibiFile.new(
      glob: Alibi::Glob.new("lib/**/*.rb"),
      pattern: Alibi::Pattern.new("TODO"),
      alibis:,
      about: "Every TODO waits on someone."
    )
  end

  private def alibi(snippet)
    Alibi::AlibiFile::Alibi.new(
      path: "lib/a.rb",
      snippet: Alibi::Snippet.new(snippet),
      answers: ANSWERS.merge(reason: "Because #{snippet}.")
    )
  end
end
