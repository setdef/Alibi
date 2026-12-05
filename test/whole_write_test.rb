# frozen_string_literal: true

require "fileutils"
require "test_helper"
require "tmpdir"

# WholeWrite on its own: the naming it is given, and the one it has when it is given none. NewFile and ExistingFile
# always give one, so the tests of those two don't reach the one it has.
class WholeWriteTest < Minitest::Test
  def setup
    @folder = Dir.mktmpdir("alibi-whole-write-")
    @path = File.join(@folder, "todos.kdl")
  end

  def teardown
    FileUtils.remove_entry(@folder)
  end

  def test_with_no_naming_the_file_that_is_there_is_replaced_whole
    File.binwrite(@path, "old\n")
    Alibi::WholeWrite.new(@path).write("new\r\n")

    assert_equal(["new\r\n", ["todos.kdl"]], [File.binread(@path), Dir.children(@folder)])
  end

  def test_the_naming_it_is_given_gives_the_temporary_file_the_name_of_the_file
    seen = []
    naming = lambda do |from, to|
      seen << [File.binread(from), File.dirname(from), to]
      File.rename(from, to)
    end
    Alibi::WholeWrite.new(@path, naming:).write("whole\n")

    assert_equal([["whole\n", @folder, @path]], seen)
    assert_equal(["whole\n", ["todos.kdl"]], [File.binread(@path), Dir.children(@folder)])
  end

  def test_the_temporary_file_is_removed_when_the_naming_leaves_it
    Alibi::WholeWrite.new(@path, naming: -> (_from, _to) {}).write("whole\n")

    assert_empty(Dir.children(@folder))
  end
end
