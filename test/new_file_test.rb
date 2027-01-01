# frozen_string_literal: true

require "fileutils"
require "test_helper"
require "tmpdir"

module Alibi
  class NewFileTest < Minitest::Test
    TAKEN = "todos.kdl exists already: Alibi doesn't replace it, so name another file, or delete this one"
    private_constant(:TAKEN)

    def setup
      @folder = Dir.mktmpdir("alibi-new-file-")
    end

    def teardown
      FileUtils.remove_entry(@folder)
    end

    def test_writes_the_whole_text_as_it_is_with_no_line_ending_changed
      NewFile.new("todos.kdl", folder: @folder).write("files \"*\"\nline\r\nend")

      assert_equal("files \"*\"\nline\r\nend", File.binread(File.join(@folder, "todos.kdl")))
    end

    def test_creates_the_folders_above_it
      NewFile.new(".config/alibi/todos.kdl", folder: @folder).write("x\n")

      assert_equal("x\n", File.read(File.join(@folder, ".config", "alibi", "todos.kdl")))
    end

    def test_a_name_that_starts_with_a_tilde_is_a_file_of_that_name_and_not_someones_home_folder
      NewFile.new("~x.kdl", folder: @folder).write("x\n")

      assert_equal(["~x.kdl"], Dir.children(@folder))
    end

    def test_a_name_in_a_folder_called_a_tilde_is_that_file_and_not_one_in_the_home_folder
      FileUtils.mkdir_p(File.join(@folder, "~"))
      File.write(File.join(@folder, "~", "x.kdl"), "mine\n")

      assert_raises(Error) { NewFile.new("~/x.kdl", folder: @folder).refuse_taken }
    end

    def test_leaves_no_other_file_beside_it
      NewFile.new("alibi/todos.kdl", folder: @folder).write("x\n")

      assert_equal(["todos.kdl"], Dir.children(File.join(@folder, "alibi")))
    end

    def test_a_file_that_exists_is_refused_before_anything_is_asked
      File.write(File.join(@folder, "todos.kdl"), "mine\n")
      error = assert_raises(Error) { NewFile.new("todos.kdl", folder: @folder).refuse_taken }

      assert_equal(TAKEN, error.message)
    end

    def test_a_file_that_exists_is_refused_by_the_write_and_is_left_as_it_is
      File.write(File.join(@folder, "todos.kdl"), "mine\n")
      error = assert_raises(Error) { NewFile.new("todos.kdl", folder: @folder).write("new\n") }

      assert_equal(TAKEN, error.message)
      assert_equal([["todos.kdl"], "mine\n"], [Dir.children(@folder), File.read(File.join(@folder, "todos.kdl"))])
    end

    def test_a_symlink_is_refused_whatever_it_points_at_and_is_left_as_it_is
      link = File.join(@folder, "todos.kdl")
      File.symlink("nowhere.kdl", link)
      error = assert_raises(Error) { NewFile.new("todos.kdl", folder: @folder).refuse_taken }

      assert_equal(TAKEN, error.message)
      assert_equal("nowhere.kdl", File.readlink(link))
    end

    def test_a_symlink_that_points_nowhere_is_not_replaced_by_the_write
      link = File.join(@folder, "todos.kdl")
      File.symlink("nowhere.kdl", link)

      assert_raises(Error) { NewFile.new("todos.kdl", folder: @folder).write("new\n") }
      assert_equal(["nowhere.kdl", ["todos.kdl"]], [File.readlink(link), Dir.children(@folder)])
    end

    def test_a_file_that_does_not_exist_is_not_refused
      assert_nil(NewFile.new("todos.kdl", folder: @folder).refuse_taken)
    end

    def test_a_file_that_appears_after_the_refusal_was_asked_is_not_replaced_by_the_write
      file = NewFile.new("todos.kdl", folder: @folder)
      file.refuse_taken
      File.write(File.join(@folder, "todos.kdl"), "someone else's\n")

      assert_raises(Error) { file.write("new\n") }
      assert_equal("someone else's\n", File.read(File.join(@folder, "todos.kdl")))
    end

    def test_a_folder_that_cannot_be_made_is_an_error_that_names_the_file_and_says_why
      File.write(File.join(@folder, ".config"), "a file\n")
      error = assert_raises(Error) { NewFile.new(".config/alibi/todos.kdl", folder: @folder).write("x\n") }

      assert_match(%r{\Acan't write \.config/alibi/todos\.kdl: }, error.message)
      assert_equal([".config"], Dir.children(@folder))
    end
  end
end
