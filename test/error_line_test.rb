# frozen_string_literal: true

require "stringio"
require "test_helper"

class ErrorLineTest < Minitest::Test
  def test_writes_the_message_after_alibi_and_a_colon
    err = StringIO.new

    Alibi::ErrorLine.new("todos.kdl: no `pattern` node").write(err)

    assert_equal("alibi: todos.kdl: no `pattern` node\n", err.string)
  end

  def test_shows_a_control_character_in_the_message_as_an_escape
    err = StringIO.new

    Alibi::ErrorLine.new("a\e[2J").write(err)

    assert_equal("alibi: a\\x1B[2J\n", err.string)
  end
end
