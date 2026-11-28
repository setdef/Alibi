# frozen_string_literal: true

require "fileutils"
require "outside_git"
require "test_helper"
require "tmpdir"

# The only tests besides ExecutableTest that start git, so they share one working tree, built once.
class ProjectTest < Minitest::Test
  ROOT = File.realpath(Dir.mktmpdir("alibi-project-"))
  private_constant(:ROOT)

  Minitest.after_run { FileUtils.remove_entry(ROOT) }

  def self.write(...)
    OutsideGit.write(...)
  end

  # Folders in no working tree: the one the command runs in, and the one that holds an alibi file.
  NOT_GIT = OutsideGit.folder("alibi-not-git-")
  ELSEWHERE = OutsideGit.folder("alibi-elsewhere-")
  private_constant(:NOT_GIT, :ELSEWHERE)

  write(NOT_GIT, [["notes.txt", "n\n"]])

  system("git", "-C", ROOT, "init", "--quiet", exception: true)
  write(
    ROOT,
    [[".gitignore", "/build/\n"], ["lib/tracked.rb", "1\n"], ["lib/deleted.rb", "2\n"], ["docs/a café.md", "3\n"]]
  )
  system("git", "-C", ROOT, "add", ".", exception: true)
  File.delete(File.join(ROOT, "lib/deleted.rb"))
  write(ROOT, [["lib/untracked.rb", "4\r\n"], ["build/output.rb", "5\n"]])
  File.symlink("tracked.rb", File.join(ROOT, "lib/link.rb"))

  # A checkout's config can name a command for git to run, and a clone is untrusted.
  # This one names a command that leaves a marker.
  FSMONITOR_ROOT = File.realpath(Dir.mktmpdir("alibi-fsmonitor-"))
  FSMONITOR_MARKER = File.join(FSMONITOR_ROOT, "marker")
  private_constant(:FSMONITOR_ROOT, :FSMONITOR_MARKER)

  Minitest.after_run { FileUtils.remove_entry(FSMONITOR_ROOT) }

  system("git", "-C", FSMONITOR_ROOT, "init", "--quiet", exception: true)
  write(FSMONITOR_ROOT, [["lib/tracked.rb", "1\n"]])
  system("git", "-C", FSMONITOR_ROOT, "add", ".", exception: true)
  File.write(File.join(FSMONITOR_ROOT, ".git/config"), <<~CONFIG, mode: "a")
    [core]
    \tfsmonitor = echo ran >'#{FSMONITOR_MARKER}'; :
  CONFIG

  # An unresolved merge conflict leaves a path in three stages of the index, and git lists it once for each.
  CONFLICT_ROOT = File.realpath(Dir.mktmpdir("alibi-conflict-"))
  private_constant(:CONFLICT_ROOT)

  Minitest.after_run { FileUtils.remove_entry(CONFLICT_ROOT) }

  def self.git(*, **)
    system("git", "-C", CONFLICT_ROOT, "-c", "user.name=Test", "-c", "user.email=test@example.com", *, **)
  end

  def self.commit(text)
    write(CONFLICT_ROOT, [["conflict.txt", text]])
    git("add", ".", exception: true)
    git("commit", "--quiet", "-m", "x", exception: true)
  end

  git("init", "--quiet", exception: true)
  commit("base\n")
  git("switch", "--quiet", "--create", "other", exception: true)
  commit("other\n")
  git("switch", "--quiet", "-", exception: true)
  commit("mine\n")
  # The merge stops on the conflict, which is the state the test needs.
  git("merge", "--quiet", "other", out: File::NULL, err: File::NULL)

  def test_a_path_with_an_unresolved_merge_conflict_is_listed_once
    assert_equal(["conflict.txt"], Alibi::Projects.new(NOT_GIT).containing(CONFLICT_ROOT).paths)
  end

  def test_runs_no_command_that_the_checkouts_config_names
    Alibi::Projects.new(NOT_GIT).containing(File.join(FSMONITOR_ROOT, "lib")).paths

    refute_path_exists(FSMONITOR_MARKER)
  end

  def test_finds_the_top_of_the_working_tree_from_a_folder_inside_it
    assert_includes(Alibi::Projects.new(NOT_GIT).containing(File.join(ROOT, "lib")).paths, "docs/a café.md")
  end

  def test_lists_tracked_and_untracked_files_but_not_ignored_deleted_or_linked_ones
    assert_equal(
      [".gitignore", "docs/a café.md", "lib/tracked.rb", "lib/untracked.rb"],
      Alibi::Projects.new(NOT_GIT).containing(ROOT).paths.sort
    )
  end

  def test_a_root_that_git_can_not_list_is_an_error_instead_of_a_project_with_no_files
    root = File.join(ROOT, "gone")

    error = assert_raises(Alibi::Error) { Alibi::GitListing.new(root).paths }

    assert_match(/\Agit couldn't list the files of #{Regexp.escape(root)}: .*gone/, error.message)
  end

  def test_reads_a_file_by_its_path_from_the_root
    file = Alibi::Projects.new(NOT_GIT).containing(File.join(ROOT, "docs")).file("lib/untracked.rb")

    assert_equal(["lib/untracked.rb:1: 4"], file.matches(/4$/).map(&:to_s))
  end

  def test_a_folder_outside_any_working_tree_is_the_root_of_the_folder_the_command_runs_in
    project = Alibi::Projects.new(NOT_GIT).containing(ELSEWHERE)

    assert_equal(["notes.txt"], project.paths)
    assert_equal(["notes.txt:1: n"], project.file("notes.txt").matches(/n/).map(&:to_s))
  end

  def test_a_folder_inside_a_working_tree_is_that_tree_wherever_the_command_runs
    assert_includes(Alibi::Projects.new(NOT_GIT).containing(File.join(ROOT, "lib")).paths, "docs/a café.md")
  end

  def test_a_folder_that_git_can_not_look_in_is_an_error_instead_of_the_folder_the_command_runs_in
    folder = File.join(ROOT, "gone")

    error = assert_raises(Alibi::Error) { Alibi::Projects.new(NOT_GIT).containing(folder) }

    assert_match(
      /\Agit couldn't find the working tree of #{Regexp.escape(folder)}: fatal: cannot change to/,
      error.message
    )
  end
end
