# frozen_string_literal: true

require "test_helper"

module Alibi
  class UnreadableTest < Minitest::Test
    def test_names_the_path_from_the_root_and_the_systems_reason
      error = Unreadable.new("/home/ada/invoices/data", Errno::EACCES.new, root: "/home/ada/invoices")

      assert_equal("can't read data, which the glob reaches: permission denied", error.message)
    end

    def test_names_the_root_as_the_folder_where_alibi_runs
      error = Unreadable.new("/home/ada/invoices", Errno::ENOENT.new, root: "/home/ada/invoices")

      assert_equal("can't read the folder where Alibi runs: no such file or directory", error.message)
    end

    def test_is_an_error_that_every_command_answers_with_one_line
      assert_kind_of(Error, Unreadable.new("/a/b", Errno::EIO.new, root: "/a"))
    end
  end
end
