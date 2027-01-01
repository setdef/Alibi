# frozen_string_literal: true

require "fileutils"
require "memory_project"
require "test_helper"
require "tmpdir"

module Alibi
  class LocatingTest < Minitest::Test
    def setup
      @folder = Dir.mktmpdir("alibi-locating-")
      @locating = Locating.new(folder: @folder, project: MemoryProject.new)
    end

    def teardown
      FileUtils.remove_entry(@folder)
    end

    def test_the_checked_alibi_file_is_the_file_as_read_checked_in_the_project_that_holds_it
      alibi_file = AlibiFile.new(
        glob: Glob.new("*.rb"), pattern: Pattern.new("TODO"), about: "Every TODO waits on someone."
      )
      File.binwrite(File.join(@folder, "todo.kdl"), Formats.one.write(alibi_file))
      locating = Locating.new(folder: @folder, project: MemoryProject.new(["a.rb", "x # TODO\n"]))
      matches = locating.checked_alibi_file("todo.kdl").unexcused.to_enum(:each).map { |match, _left| match.address }

      assert_equal(["a.rb:1:5"], matches)
    end

    def test_the_checked_alibi_file_that_does_not_exist_is_the_error_of_a_file_that_does_not_exist
      error = assert_raises(Error) { @locating.checked_alibi_file("none.kdl") }

      assert_includes(error.message, "none.kdl doesn't exist: write it first with alibi init")
    end
  end
end
