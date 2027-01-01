# frozen_string_literal: true

require "project_tree"

# Real folders, since a walk is I/O.
class ProjectTest < Minitest::Test
  def test_lists_the_regular_files_dot_files_and_nested_folders_included_and_follows_no_symlink
    above_lib = %w[.config/c.yml .hidden README build/out.rb crates/a/target/t.rs]
    lib = %w[lib/a.rb lib/deep/er/b.rb lib/tmp/t.rb lib/vendor/v.rb]

    assert_equal(above_lib + lib, ProjectTree.matched("**/*"))
  end

  # In the C locale, Ruby gives the folder where it runs as bytes, and a glob is UTF-8.
  def test_a_glob_matches_names_that_are_not_ascii_when_the_root_comes_as_bytes
    root = ScratchFolder.make("alibi-\u00e9-")
    ScratchFolder.write(root, [["caf\u00e9/a.rb", "1\n"]])
    glob = Alibi::Glob.new("{lib,caf\u00e9}/*.rb").alternatives

    assert_equal(["caf\u00e9/a.rb"], glob.select(Alibi::Project.new(root.b).paths(glob)))
  end

  def test_reads_a_file_by_its_path_from_the_root
    file = Alibi::Project.new(ProjectTree::ROOT).file("lib/deep/er/b.rb")

    assert_equal(["lib/deep/er/b.rb:1: lib/deep/er/b.rb"], file.matches(/deep/).map(&:to_s))
  end

  def test_a_root_that_is_gone_is_an_error_instead_of_a_project_with_no_files
    project = Alibi::Project.new(File.join(ProjectTree::ROOT, "gone"))

    error = assert_raises(Alibi::Error) { project.paths(Alibi::Glob.new("**/*").alternatives) }

    assert_equal("can't read the folder where Alibi runs: no such file or directory", error.message)
  end

  def test_a_file_that_can_not_be_read_is_an_error_that_names_it
    project = Alibi::Project.new(ProjectTree::ROOT)

    error = assert_raises(Alibi::Error) { project.file("lib/gone.rb") }

    assert_equal("can't read lib/gone.rb, which the glob reaches: no such file or directory", error.message)
  end

  # A system where a folder can't be made unreadable (Windows, or a run as root) lists its files, as that system's
  # own programs would read them.
  def test_a_folder_that_can_not_be_read_is_an_error_only_when_the_glob_can_reach_into_it
    root = ScratchFolder.make("alibi-locked-")
    ScratchFolder.write(root, [["data/inside.txt", "7\n"], ["lib/a.rb", "1\n"]])
    folder = File.join(root, "data")
    project = Alibi::Project.new(root)
    File.chmod(0o000, folder)

    assert_equal(%w[lib/a.rb], project.paths(Alibi::Glob.new("lib/**/*.rb").alternatives))
    assert_unreadable(project)
  ensure
    File.chmod(0o700, folder)
  end

  private def assert_unreadable(project)
    paths = project.paths(Alibi::Glob.new("**/*").alternatives)

    assert_equal(%w[data/inside.txt lib/a.rb], paths)
  rescue Alibi::Error => e
    assert_equal("can't read data, which the glob reaches: permission denied", e.message)
  end
end
