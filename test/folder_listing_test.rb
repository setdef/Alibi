# frozen_string_literal: true

require "outside_git"
require "test_helper"

# Real folders, since a walk is I/O. Neither is in a working tree, so the tests don't depend on where the checkout is.
class FolderListingTest < Minitest::Test
  ROOT = OutsideGit.folder("alibi-folder-")
  OUTSIDE = OutsideGit.folder("alibi-outside-")
  private_constant(:ROOT, :OUTSIDE)

  OutsideGit.write(
    ROOT,
    [["README", "1\n"], ["lib/a.rb", "2\n"], ["lib/deep/er/b.rb", "3\n"], [".config/c.yml", "4\n"], [".hidden", "5\n"]]
  )
  FileUtils.mkdir_p(File.join(ROOT, "empty"))
  OutsideGit.write(OUTSIDE, [["secret.txt", "6\n"]])
  File.symlink(OUTSIDE, File.join(ROOT, "linked_folder"))
  File.symlink(File.join(OUTSIDE, "secret.txt"), File.join(ROOT, "lib/linked_file.txt"))
  File.symlink("lib", File.join(ROOT, "linked_inside"))

  def test_walks_every_regular_file_under_the_root_dot_folders_and_nested_folders_included
    assert_equal(
      [".config/c.yml", ".hidden", "README", "lib/a.rb", "lib/deep/er/b.rb"],
      Alibi::Project.new(ROOT, Alibi::FolderListing.new(ROOT)).paths.sort
    )
  end

  def test_reads_a_file_by_its_path_from_the_root
    file = Alibi::Project.new(ROOT, Alibi::FolderListing.new(ROOT)).file("lib/deep/er/b.rb")

    assert_equal(["lib/deep/er/b.rb:1: 3"], file.matches(/3$/).map(&:to_s))
  end

  def test_a_root_that_is_gone_is_an_error_instead_of_a_project_with_no_files
    assert_raises(Errno::ENOENT) { Alibi::FolderListing.new(File.join(ROOT, "gone")).paths }
  end

  # A system where a folder can't be made unreadable (Windows, or a run as root) lists its files, as that system's
  # own programs would read them.
  def test_a_folder_that_can_not_be_read_is_an_error_instead_of_files_it_never_listed
    folder = File.join(ROOT, "locked")
    OutsideGit.write(ROOT, [["locked/inside.txt", "7\n"]])
    File.chmod(0o000, folder)
    paths = Alibi::FolderListing.new(File.join(ROOT, "locked")).paths if File.readable?(folder)

    assert_equal(["inside.txt"], paths) if paths
    assert_raises(Errno::EACCES) { Alibi::FolderListing.new(folder).paths } unless paths
  ensure
    File.chmod(0o700, folder)
    FileUtils.remove_entry(folder)
  end
end
