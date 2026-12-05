# frozen_string_literal: true

require "test_helper"

class ListCommandTest < Minitest::Test
  def test_is_what_to_run_to_list_the_alibis_of_an_alibi_file
    assert_equal("alibi list .config/alibi/todos.kdl", Alibi::ListCommand.new(".config/alibi/todos.kdl").to_s)
  end

  def test_with_an_id_is_what_to_run_to_list_the_alibi_that_the_id_starts
    command = Alibi::ListCommand.new(".config/alibi/todos.kdl", id: "0a916d4")

    assert_equal("alibi list .config/alibi/todos.kdl --id 0a916d4", command.to_s)
  end

  def test_names_the_alibi_file_as_a_shell_reads_it
    assert_equal("alibi list my\\ dir/it\\'s.kdl", Alibi::ListCommand.new("my dir/it's.kdl").to_s)
  end

  def test_names_an_alibi_file_that_would_be_taken_for_an_option_or_a_command_as_a_path
    assert_equal("alibi list ./-a.kdl", Alibi::ListCommand.new("-a.kdl").to_s)
    assert_equal("alibi list ./unsafe --id 0a916d4", Alibi::ListCommand.new("unsafe", id: "0a916d4").to_s)
  end
end
