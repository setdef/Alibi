# frozen_string_literal: true

require "add_walk_fixtures"

# What a walk costs and what it keeps safe: the project is checked once for the walk's first match and once for each
# alibi written, since the check that finds the match after an alibi is the check with the alibi, and the file is read
# again before each write.
class CommandLineAddWalkChecksTest < Minitest::Test
  include AddWalkFixtures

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
    super
    @projects = CountingProject.new(["lib/a.rb", CODE], ["test/a.rb", "# TODO\n"])
  end

  def test_checks_the_project_once_at_the_start_and_once_for_each_alibi_it_writes
    walk(launch: editor_writing(*texts(1), *texts(2), *texts(3)))

    assert_equal(4, @projects.checks)
  end

  def test_checks_nothing_for_a_match_it_leaves_for_a_fix_of_the_code
    walk(launch: editor_writing(*texts(1), "", *texts(3)))

    assert_equal(3, @projects.checks)
  end

  def test_checks_the_project_once_when_no_alibi_is_written
    walk

    assert_equal(1, @projects.checks)
  end

  def test_checks_the_project_before_and_after_for_one_match_named_on_the_command_line
    add

    assert_equal(2, @projects.checks)
  end

  def test_the_alibi_a_step_writes_stays_in_the_alibi_file_for_the_next_step
    walk(launch: editor_writing(*texts(1), *texts(2), *texts(3)))

    assert_equal(written_for(1, 2, 3), written)
  end

  def test_a_file_that_someone_else_changes_while_a_later_match_is_asked_is_refused_and_left_as_it_is
    others = "someone else's\n"
    launch = RecordingLaunch.new do |path|
      File.binwrite(File.join(@folder, "todo.kdl"), others) if File.basename(path) == "tried.txt" && @answered == 4
      @answered = (@answered || 0) + 1
      File.write(path, "answer #{@answered}\n")
    end

    assert_equal(2, walk(launch:))
    assert_equal(others, written)
    assert_includes(@err.string, "todo.kdl changed since Alibi read it, so nothing was written: run the command again")
  end
end
