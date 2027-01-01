# frozen_string_literal: true

require "test_helper"

module Alibi
  class ListCommandLineTest < Minitest::Test
    def test_is_the_command_line_that_lists_the_alibis_of_an_alibi_file
      assert_equal("alibi list .config/alibi/todos.kdl", ListCommandLine.new(".config/alibi/todos.kdl").to_s)
    end

    def test_with_an_id_is_the_command_line_that_lists_the_alibi_that_the_id_starts
      command_line = ListCommandLine.new(".config/alibi/todos.kdl", id: "0a916d4")

      assert_equal("alibi list .config/alibi/todos.kdl --id 0a916d4", command_line.to_s)
    end

    def test_names_an_alibi_file_that_would_be_taken_for_an_option_or_a_command_as_a_path
      assert_equal("alibi list ./-a.kdl", ListCommandLine.new("-a.kdl").to_s)
      assert_equal("alibi list ./unsafe --id 0a916d4", ListCommandLine.new("unsafe", id: "0a916d4").to_s)
    end
  end
end
