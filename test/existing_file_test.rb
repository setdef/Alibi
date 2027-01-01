# frozen_string_literal: true

require "fileutils"
require "test_helper"
require "tmpdir"

module Alibi
  class ExistingFileTest < Minitest::Test
    def setup
      @folder = Dir.mktmpdir("alibi-existing-file-")
      File.binwrite(File.join(@folder, "todos.kdl"), "old\n")
    end

    def teardown
      FileUtils.remove_entry(@folder)
    end

    def test_replaces_the_file_whole_and_leaves_nothing_beside_it
      read("todos.kdl").write("new\r\n")

      assert_equal(["new\r\n", ["todos.kdl"]], [File.binread(File.join(@folder, "todos.kdl")), Dir.children(@folder)])
    end

    def test_answers_the_file_as_it_is_now_that_it_is_written_which_it_replaces_again_only_while_it_is_as_written
      written = read("todos.kdl").write("new\n")
      written.write("newer\n")

      assert_equal("newer\n", File.binread(File.join(@folder, "todos.kdl")))
    end

    def test_the_file_as_written_is_refused_when_someone_else_changed_it_after_the_write
      written = read("todos.kdl").write("new\n")
      File.binwrite(File.join(@folder, "todos.kdl"), "someone else's\n")
      error = assert_raises(Error) { written.write("newer\n") }

      assert_includes(error.message, "todos.kdl changed since Alibi read it, so nothing was written")
      assert_equal("someone else's\n", File.binread(File.join(@folder, "todos.kdl")))
    end

    def test_the_file_as_written_compares_what_it_wrote_to_the_bytes_of_the_file_whatever_the_text_holds
      written = read("todos.kdl").write("caf\u00E9\r\n")
      written.write("again\n")

      assert_equal("again\n", File.binread(File.join(@folder, "todos.kdl")))
    end

    def test_writes_the_file_that_a_symlink_links_to_so_that_the_symlink_stays_one
      File.binwrite(File.join(@folder, "real.kdl"), "real\n")
      File.symlink("real.kdl", File.join(@folder, "link.kdl"))
      read("link.kdl").write("new\n")

      assert_equal("new\n", File.binread(File.join(@folder, "real.kdl")))
      assert(File.symlink?(File.join(@folder, "link.kdl")))
      assert_equal(%w[link.kdl real.kdl todos.kdl], Dir.children(@folder).sort)
    end

    def test_a_file_that_does_not_exist_is_an_error_that_says_to_write_it_with_init
      error = assert_raises(Error) { read("none.kdl") }

      assert_equal(
        "none.kdl doesn't exist: write it first with alibi init none.kdl --files=GLOB --pattern=REGEX",
        error.message
      )
    end

    def test_a_file_that_is_a_folder_is_an_error_that_says_why_without_rubys_words
      Dir.mkdir(File.join(@folder, "folder.kdl"))
      error = assert_raises(Error) { read("folder.kdl") }

      assert_match(/\Afolder\.kdl: can't read the alibi file: [a-z ]+\z/, error.message)
    end

    def test_a_file_that_changed_since_it_was_read_is_left_as_it_is
      file = read("todos.kdl")
      File.binwrite(File.join(@folder, "todos.kdl"), "someone else's\n")
      error = assert_raises(Error) { file.write("new\n") }

      assert_equal(
        "todos.kdl changed since Alibi read it, so nothing was written: run the command again",
        error.message
      )
      assert_equal("someone else's\n", File.binread(File.join(@folder, "todos.kdl")))
    end

    def test_a_rename_that_fails_is_an_error_that_names_the_file_and_leaves_it_as_it_was
      rename = -> (_from, _to) { raise(Errno::EACCES) }
      error = assert_raises(Error) { read("todos.kdl", rename:).write("new\n") }

      assert_equal("can't write todos.kdl: permission denied", error.message)
      assert_equal(["old\n", ["todos.kdl"]], [File.binread(File.join(@folder, "todos.kdl")), Dir.children(@folder)])
    end

    def test_a_file_that_is_gone_when_it_is_written_is_an_error_that_names_it
      file = read("todos.kdl")
      File.delete(File.join(@folder, "todos.kdl"))
      error = assert_raises(Error) { file.write("new\n") }

      assert_equal("can't write todos.kdl: no such file or directory", error.message)
      assert_empty(Dir.children(@folder))
    end

    private def read(name, **)
      ExistingFile.read(name, folder: @folder, **)
    end
  end
end
