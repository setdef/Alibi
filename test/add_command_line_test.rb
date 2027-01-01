# frozen_string_literal: true

require "test_helper"

module Alibi
  class AddCommandLineTest < Minitest::Test
    def test_is_the_command_line_that_adds_an_alibi_for_a_match
      command_line = AddCommandLine.new(".config/alibi/todos.kdl", "lib/a.rb:2:20")

      assert_equal("alibi add .config/alibi/todos.kdl lib/a.rb:2:20", command_line.to_s)
    end

    def test_ends_with_the_flags_it_is_given
      given = ["--tried-file t.txt", "--reason-file PATH"]
      command_line = AddCommandLine.new("todos.kdl", "lib/a.rb:2", given:)

      assert_equal("alibi add todos.kdl lib/a.rb:2 --tried-file t.txt --reason-file PATH", command_line.to_s)
    end

    def test_writes_the_alibi_file_as_a_file_word_and_the_match_address_as_a_shell_word
      command_line = AddCommandLine.new("unsafe", "my dir/Makefile:3", windows: false)

      assert_equal("alibi add ./unsafe my\\ dir/Makefile:3", command_line.to_s)
    end

    def test_writes_each_in_double_quotes_for_windows_when_it_holds_more_than_a_shell_word_needs
      command_line = AddCommandLine.new("my todos.kdl", "my dir/Makefile:3", windows: true)

      assert_equal(%(alibi add "my todos.kdl" "my dir/Makefile:3"), command_line.to_s)
    end

    def test_writes_for_the_system_it_runs_on_when_it_is_not_told
      command_line = AddCommandLine.new("my todos.kdl", "lib/a.rb:2")

      assert_equal("alibi add #{FileWord.new('my todos.kdl')} lib/a.rb:2", command_line.to_s)
    end
  end
end
