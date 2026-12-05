# frozen_string_literal: true

require "fileutils"
require "test_helper"
require "tmpdir"

# The temporary file that NewFile writes to before it links it to the file's name: where it is, what it is called, how
# it is made, and that it is removed on every path.
class NewFileTemporaryTest < Minitest::Test
  # Gives the same digits every time, so that a test can put a file where the temporary file will go.
  class FixedRandom
    def initialize(digits)
      @digits = digits
      freeze
    end

    def hex(_bytes)
      @digits
    end
  end
  private_constant(:FixedRandom)

  def setup
    @folder = Dir.mktmpdir("alibi-new-file-temporary-")
  end

  def teardown
    FileUtils.remove_entry(@folder)
  end

  def test_writes_to_a_temporary_file_in_the_folder_of_the_file_and_links_it
    seen = []
    link = lambda do |from, to|
      seen << [File.dirname(from), File.read(from), to]
      File.link(from, to)
    end
    Alibi::NewFile.new("alibi/todos.kdl", folder: @folder, link:).write("whole\n")
    folder = File.join(@folder, "alibi")

    assert_equal([[folder, "whole\n", File.join(folder, "todos.kdl")]], seen)
  end

  def test_the_file_has_the_mode_that_the_umask_gives_any_file_the_user_makes
    File.write(File.join(@folder, "made-by-the-user"), "x\n")
    new_file("todos.kdl").write("x\n")

    assert_equal(mode("made-by-the-user"), mode("todos.kdl"))
  end

  def test_the_temporary_file_has_a_short_name_whatever_the_name_of_the_file_is
    seen = []
    link = lambda do |from, to|
      seen << File.basename(from).size
      File.link(from, to)
    end
    new_file("#{'a' * 200}.kdl", link:).write("x\n")

    assert_operator(seen.first, :<, 40)
  end

  def test_writes_through_no_symlink_that_stands_at_the_name_of_the_temporary_file_and_leaves_it_there
    victim = File.join(@folder, "victim")
    File.write(victim, "mine\n")
    File.symlink(victim, File.join(@folder, ".fixed.tmp"))
    error = assert_raises(Alibi::Error) { new_file("todos.kdl", random: FixedRandom.new("fixed")).write("new\n") }

    assert_match(/\Acan't write todos\.kdl: /, error.message)
    assert_equal(["mine\n", victim], [File.read(victim), File.readlink(File.join(@folder, ".fixed.tmp"))])
  end

  def test_removes_only_a_temporary_file_that_it_made
    File.write(File.join(@folder, ".fixed.tmp"), "someone else's\n")

    assert_raises(Alibi::Error) { new_file("todos.kdl", random: FixedRandom.new("fixed")).write("new\n") }
    assert_equal("someone else's\n", File.read(File.join(@folder, ".fixed.tmp")))
  end

  def test_removes_the_temporary_file_when_the_link_fails
    link = -> (_from, _to) { raise(Errno::EACCES) }
    error = assert_raises(Alibi::Error) { new_file("todos.kdl", link:).write("x\n") }

    assert_equal("can't write todos.kdl: permission denied", error.message)
    assert_empty(Dir.children(@folder))
  end

  def test_removes_the_temporary_file_when_the_link_fails_and_so_does_the_rename
    link = -> (_from, _to) { raise(Errno::EPERM) }
    rename = -> (_from, _to) { raise(Errno::EACCES) }
    error = assert_raises(Alibi::Error) { new_file("todos.kdl", link:, rename:).write("x\n") }

    assert_equal("can't write todos.kdl: permission denied", error.message)
    assert_empty(Dir.children(@folder))
  end

  def test_removes_the_temporary_file_after_the_link_made_the_file
    new_file("todos.kdl").write("x\n")

    assert_equal(["todos.kdl"], Dir.children(@folder))
  end

  def test_removes_the_temporary_file_when_the_write_fails_half_way
    full = Object.new
    full.define_singleton_method(:to_s) { raise(Errno::ENOSPC) }
    error = assert_raises(Alibi::Error) { new_file("todos.kdl").write(full) }

    assert_equal("can't write todos.kdl: no space left on device", error.message)
    assert_empty(Dir.children(@folder))
  end

  def test_removes_the_temporary_file_when_someone_presses_ctrl_c
    link = -> (_from, _to) { raise(Interrupt) }

    assert_raises(Interrupt) { new_file("todos.kdl", link:).write("x\n") }
    assert_empty(Dir.children(@folder))
  end

  private def new_file(name, **)
    Alibi::NewFile.new(name, folder: @folder, **)
  end

  private def mode(name)
    File.stat(File.join(@folder, name)).mode & 0o777
  end
end
