# frozen_string_literal: true

require "fileutils"
require "test_helper"
require "tmpdir"

class LocatingTest < Minitest::Test
  # Stands for Projects: gives back the folder it was asked about.
  class Folders
    def containing(folder)
      folder
    end
  end

  def setup
    @folder = Dir.mktmpdir("alibi-locating-")
    @locating = Alibi::Locating.new(folder: @folder, projects: Folders.new)
  end

  def teardown
    FileUtils.remove_entry(@folder)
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
end
