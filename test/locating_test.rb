# frozen_string_literal: true

require "fileutils"
require "memory_project"
require "test_helper"
require "tmpdir"

class LocatingTest < Minitest::Test
  # Stands for Projects: gives back the folder it was asked about.
  class Folders
    def containing(folder)
      folder
    end
  end

  # Stands for Projects: remembers each folder it was asked about, and gives a project of one file.
  class AskedProjects
    attr_reader(:asked)

    def initialize
      @asked = []
    end

    def containing(folder)
      @asked.push(folder)
      MemoryProject.new(["a.rb", "x # TODO\n"])
    end
  end

  def setup
    @folder = Dir.mktmpdir("alibi-locating-")
    @locating = Alibi::Locating.new(folder: @folder, projects: Folders.new)
  end

  def teardown
    FileUtils.remove_entry(@folder)
  end

  def test_the_checked_alibi_file_is_the_file_as_read_checked_in_the_project_that_holds_it
    alibi_file = Alibi::AlibiFile.new(
      glob: Alibi::Glob.new("*.rb"), pattern: Alibi::Pattern.new("TODO"), about: "Every TODO waits on someone."
    )
    File.binwrite(File.join(@folder, "todo.kdl"), Alibi::Formats.one.write(alibi_file))
    locating = Alibi::Locating.new(folder: @folder, projects: MemoryProject.new(["a.rb", "x # TODO\n"]))
    matches = locating.checked_alibi_file("todo.kdl").unexcused.to_enum(:each).map { |match, _left| match.address }

    assert_equal(["a.rb:1:5"], matches)
  end

  def test_the_checked_alibi_file_is_checked_in_the_project_of_the_folder_that_holds_the_file
    Dir.mkdir(File.join(@folder, "sub"))
    write_alibi_file(File.join(@folder, "sub", "todo.kdl"))
    projects = AskedProjects.new
    Alibi::Locating.new(folder: @folder, projects:).checked_alibi_file("sub/todo.kdl")

    assert_equal([File.join(@folder, "sub")], projects.asked)
  end

  def test_the_checked_alibi_file_that_does_not_exist_is_the_error_of_a_file_that_does_not_exist
    error = assert_raises(Alibi::Error) { @locating.checked_alibi_file("none.kdl") }

    assert_includes(error.message, "none.kdl doesn't exist: write it first with alibi init")
  end

  def test_the_project_of_an_alibi_file_that_is_not_written_yet_is_the_project_of_the_folder_that_exists_above_it
    assert_equal(@folder, @locating.project_of(".config/alibi/todos.kdl"))
  end

  def test_the_project_of_a_name_that_starts_with_a_tilde_is_the_project_of_the_folder_and_not_a_home_folder
    assert_equal(@folder, @locating.project_of("~x.kdl"))
  end

  def test_the_project_of_a_name_in_a_folder_called_a_tilde_is_not_that_of_the_home_folder
    assert_equal(@folder, @locating.project_of("~/alibi/todos.kdl"))
  end

  private def write_alibi_file(path)
    alibi_file = Alibi::AlibiFile.new(
      glob: Alibi::Glob.new("*.rb"), pattern: Alibi::Pattern.new("TODO"), about: "Every TODO waits on someone."
    )
    File.binwrite(path, Alibi::Formats.one.write(alibi_file))
  end
end
