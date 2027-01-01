# frozen_string_literal: true

require "test_helper"

module Alibi
  class FileWordTest < Minitest::Test
    def test_is_the_name_of_an_alibi_file_with_a_dot_or_a_slash_as_it_is
      assert_equal(".config/alibi/todos.kdl", word(".config/alibi/todos.kdl"))
      assert_equal("todos.kdl", word("todos.kdl"))
    end

    def test_is_the_name_as_a_posix_shell_reads_it
      assert_equal("my\\ dir/it\\'s.kdl", word("my dir/it's.kdl"))
      assert_equal("a\\\\b.kdl", word("a\\b.kdl"))
    end

    def test_is_the_name_as_powershell_and_cmd_read_it_on_windows
      assert_equal(%("my dir\\it's.kdl"), word("my dir\\it's.kdl", windows: true))
      assert_equal(%("pa(ren)&.kdl"), word("pa(ren)&.kdl", windows: true))
    end

    def test_is_a_name_with_nothing_for_a_shell_to_read_as_it_is_on_windows
      assert_equal(".config/alibi/todos-1.kdl", word(".config/alibi/todos-1.kdl", windows: true))
      assert_equal("C:/src/todos.kdl", word("C:/src/todos.kdl", windows: true))
      assert_equal("Dir_1/to-do+2.kdl", word("Dir_1/to-do+2.kdl", windows: true))
    end

    def test_is_a_windows_path_with_a_backslash_in_quotes_since_bash_reads_one_bare_as_an_escape
      assert_equal(%(".config\\alibi\\todos.kdl"), word(".config\\alibi\\todos.kdl", windows: true))
    end

    def test_is_a_path_when_an_option_or_a_command_could_be_mistaken_for_the_name
      [false, true].each do |windows|
        assert_equal("./-a.kdl", word("-a.kdl", windows:))
        assert_equal("./unsafe", word("unsafe", windows:))
      end
    end

    def test_is_a_name_with_a_slash_and_no_dot_as_it_is_since_a_command_has_neither
      [false, true].each { |windows| assert_equal("todos/never", word("todos/never", windows:)) }
    end

    def test_is_the_path_that_stands_for_a_name_as_the_shell_reads_it
      assert_equal("./a\\ b", word("a b"))
      assert_equal(%("./-a b.kdl"), word("-a b.kdl", windows: true))
    end

    private def word(name, windows: false)
      FileWord.new(name, windows:).to_s
    end
  end
end
