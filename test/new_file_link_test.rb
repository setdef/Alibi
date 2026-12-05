# frozen_string_literal: true

require "fileutils"
require "test_helper"
require "tmpdir"

# How NewFile gives the temporary file the file's name: by a hard link, which the system refuses when the name is
# taken, and by a rename only where the file system has no hard links.
class NewFileLinkTest < Minitest::Test
  TAKEN = "todos.kdl exists already: Alibi doesn't replace it, so name another file, or delete this one"
  NO_LINKS = [Errno::EPERM, Errno::EXDEV, Errno::ENOTSUP, Errno::EOPNOTSUPP, Errno::ENOSYS, Errno::EINVAL].freeze
  private_constant(:TAKEN, :NO_LINKS)

  def setup
    @folder = Dir.mktmpdir("alibi-new-file-link-")
  end

  def teardown
    FileUtils.remove_entry(@folder)
  end

  def test_gives_the_file_its_name_by_a_link_and_never_renames
    rename = -> (_from, _to) { flunk("renamed a file where links work") }
    new_file(rename:).write("whole\n")

    assert_equal(["whole\n", ["todos.kdl"]], [File.read(path), Dir.children(@folder)])
  end

  def test_a_file_that_appears_in_the_instant_before_the_link_is_not_replaced
    link = taking { File.write(path, "someone else's\n") }

    assert_raises(Alibi::Error) { new_file(link:).write("new\n") }
    assert_equal(["someone else's\n", ["todos.kdl"]], [File.read(path), Dir.children(@folder)])
  end

  def test_the_refusal_of_a_file_that_appears_is_the_one_for_a_file_that_exists
    error = assert_raises(Alibi::Error) { new_file(link: taking { File.write(path, "x\n") }).write("new\n") }

    assert_equal(TAKEN, error.message)
  end

  def test_a_folder_that_appears_in_the_instant_before_the_link_is_refused_and_left_as_it_is
    error = assert_raises(Alibi::Error) { new_file(link: taking { Dir.mkdir(path) }).write("new\n") }

    assert_equal([TAKEN, true, ["todos.kdl"]], [error.message, File.directory?(path), Dir.children(@folder)])
  end

  def test_a_symlink_that_appears_in_the_instant_before_the_link_is_refused_and_left_as_it_is
    link = taking { File.symlink("nowhere.kdl", path) }

    assert_raises(Alibi::Error) { new_file(link:).write("new\n") }
    assert_equal(["nowhere.kdl", ["todos.kdl"]], [File.readlink(path), Dir.children(@folder)])
  end

  def test_where_the_file_system_has_no_links_the_rename_gives_the_file_its_name
    NO_LINKS.each do |refusal|
      folder = Dir.mktmpdir("alibi-new-file-no-links-")
      link = -> (_from, _to) { raise(refusal) }
      Alibi::NewFile.new("todos.kdl", folder:, link:).write("by rename\n")

      assert_equal(["by rename\n", ["todos.kdl"]], [File.read(File.join(folder, "todos.kdl")), Dir.children(folder)])
    ensure
      FileUtils.remove_entry(folder)
    end
  end

  def test_where_the_file_system_has_no_links_a_file_that_appeared_is_still_refused_before_the_rename
    link = -> (_from, _to) { File.write(path, "someone else's\n") && raise(Errno::EPERM) }
    error = assert_raises(Alibi::Error) { new_file(link:).write("new\n") }

    assert_equal([TAKEN, "someone else's\n", ["todos.kdl"]], [error.message, File.read(path), Dir.children(@folder)])
  end

  def test_where_the_file_system_has_no_links_a_folder_that_appeared_is_still_refused_and_never_renamed_over
    link = -> (_from, _to) { Dir.mkdir(path) && raise(Errno::EPERM) }
    error = assert_raises(Alibi::Error) { new_file(link:, rename: never_renamed).write("new\n") }

    assert_equal([TAKEN, true, ["todos.kdl"]], [error.message, File.directory?(path), Dir.children(@folder)])
  end

  def test_where_the_file_system_has_no_links_a_symlink_that_appeared_is_still_refused_and_never_renamed_over
    link = -> (_from, _to) { File.symlink("nowhere.kdl", path) && raise(Errno::EPERM) }
    error = assert_raises(Alibi::Error) { new_file(link:, rename: never_renamed).write("new\n") }

    assert_equal([TAKEN, "nowhere.kdl", ["todos.kdl"]], [error.message, File.readlink(path), Dir.children(@folder)])
  end

  def test_a_link_that_fails_for_another_reason_is_an_error_that_says_why_and_never_falls_back_to_a_rename
    link = -> (_from, _to) { raise(Errno::EIO) }
    rename = -> (_from, _to) { flunk("renamed after a link failed for a reason that isn't a lack of links") }
    error = assert_raises(Alibi::Error) { new_file(link:, rename:).write("x\n") }

    assert_equal(["can't write todos.kdl: input/output error", []], [error.message, Dir.children(@folder)])
  end

  private def never_renamed
    -> (_from, _to) { flunk("renamed over what stands at the file's name") }
  end

  # A link that puts something at the file's name first, as a person or a program would in that instant, and then links.
  private def taking
    lambda do |from, to|
      yield
      File.link(from, to)
    end
  end

  private def new_file(**)
    Alibi::NewFile.new("todos.kdl", folder: @folder, **)
  end

  private def path
    File.join(@folder, "todos.kdl")
  end
end
