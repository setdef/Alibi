# frozen_string_literal: true

require "test_helper"

class FileWordTest < Minitest::Test
  def test_is_the_name_of_an_alibi_file_with_a_dot_or_a_slash_as_it_is
    assert_equal(".config/alibi/todos.kdl", Alibi::FileWord.new(".config/alibi/todos.kdl").to_s)
    assert_equal("todos.kdl", Alibi::FileWord.new("todos.kdl").to_s)
  end

  def test_is_the_name_as_a_shell_reads_it
    assert_equal("my\\ dir/it\\'s.kdl", Alibi::FileWord.new("my dir/it's.kdl").to_s)
  end

  def test_is_a_path_when_an_option_or_a_command_could_be_mistaken_for_the_name
    assert_equal("./-a.kdl", Alibi::FileWord.new("-a.kdl").to_s)
    assert_equal("./unsafe", Alibi::FileWord.new("unsafe").to_s)
  end
end
