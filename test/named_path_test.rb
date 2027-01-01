# frozen_string_literal: true

require "scratch_folder"
require "test_helper"

class NamedPathTest < Minitest::Test
  OUTSIDE = "is outside the folder where Alibi runs, which is where every glob starts: keep the alibi file in the " \
    "project, or, if this folder is below the top of the project, run Alibi at the top"
  private_constant(:OUTSIDE)

  def setup
    @root = ScratchFolder.make("alibi-named-path-")
    ScratchFolder.write(@root, [["project/lib/a.rb", "1\n"], ["shared.kdl", "1\n"]])
    @project = File.join(@root, "project")
  end

  def test_is_from_the_folder_unless_the_name_is_absolute
    assert_equal(File.join(@project, "a.kdl"), named("a.kdl").to_s)
    assert_equal(File.join(@root, "shared.kdl"), named(File.join(@root, "shared.kdl")).to_s)
  end

  def test_an_alibi_file_below_the_folder_is_inside_even_one_that_does_not_exist_yet
    [
      "todos.kdl",
      ".config/alibi/todos.kdl",
      "../project/.config/alibi/todos.kdl",
      File.join(@project, "todos.kdl"),
    ].each { |name| assert_nil(named(name).refuse_outside, name) }
  end

  def test_an_alibi_file_anywhere_else_is_an_error
    assert_outside("../.config/alibi/todos.kdl", folder: File.join(@project, "lib"))
    assert_outside("../todos.kdl", folder: @project)
    assert_outside(File.join(@root, "shared.kdl"), folder: @project)
  end

  def test_an_alibi_file_in_the_project_that_links_to_one_elsewhere_is_inside
    File.symlink(File.join(@root, "shared.kdl"), File.join(@project, "linked.kdl"))

    assert_nil(named("linked.kdl").refuse_outside)
  end

  # As on macOS, where /tmp is a symlink, and Dir.pwd gives the folder it leads to.
  def test_a_path_through_another_name_of_the_folder_is_inside
    File.symlink(@project, File.join(@root, "other"))

    assert_nil(named(File.join(@root, "other", "todos.kdl")).refuse_outside)
  end

  def test_a_path_in_another_letter_case_is_inside_where_the_system_reads_it_as_the_folder
    shouted = File.join(@root, "PROJECT")
    name = File.join(shouted, "todos.kdl")

    File.exist?(shouted) ? assert_nil(named(name).refuse_outside) : assert_outside(name, folder: @project)
  end

  private def named(name, folder: @project)
    Alibi::NamedPath.new(name, folder:)
  end

  private def assert_outside(name, folder:)
    error = assert_raises(Alibi::Error, name) { named(name, folder:).refuse_outside }

    assert_equal(OUTSIDE, error.message)
  end
end
