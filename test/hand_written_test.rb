# frozen_string_literal: true

require "test_helper"

# What Alibi says of an alibi file with no `format` node, which someone wrote by hand.
class HandWrittenTest < Minitest::Test
  TEXT = %(files "lib/**/*.rb"\npattern "TODO"\n)
  private_constant(:TEXT)

  def test_an_alibi_file_with_no_format_node_is_an_error_that_says_how_to_create_it_anew
    error = assert_raises(Alibi::Error) { Alibi::AlibiFile.parse(TEXT, name: "todos.kdl") }

    assert_equal(
      "was written by hand, and Alibi reads only an alibi file that it wrote and sealed: " \
        "move it aside, run alibi init todos.kdl --files GLOB " \
        "--pattern REGEX with its glob and pattern, then run alibi add todos.kdl, which walks each match",
      error.message
    )
  end

  def test_names_the_alibi_file_as_a_shell_reads_it
    error = assert_raises(Alibi::Error) { Alibi::AlibiFile.parse(TEXT, name: "my todos.kdl") }

    file = Alibi::FileWord.new("my todos.kdl")

    assert_includes(error.message, "alibi init #{file} --files")
    assert_includes(error.message, "alibi add #{file}, which")
  end

  def test_names_a_file_that_a_command_could_be_mistaken_for_as_a_path
    error = assert_raises(Alibi::Error) { Alibi::AlibiFile.parse(TEXT, name: "todos") }

    assert_includes(error.message, "alibi init ./todos --files")
  end

  def test_an_alibi_file_with_no_name_is_written_as_file_dot_kdl
    error = assert_raises(Alibi::Error) { Alibi::AlibiFile.parse(TEXT) }

    assert_includes(error.message, "alibi init FILE.kdl --files GLOB --pattern REGEX")
    assert_includes(error.message, "alibi add FILE.kdl, which walks each match")
  end

  def test_an_alibi_file_that_holds_nothing_is_written_by_hand_too
    error = assert_raises(Alibi::Error) { Alibi::AlibiFile.parse("// Nothing yet.\n") }

    assert_match(/\Awas written by hand, and Alibi reads only an alibi file that it wrote and sealed: /, error.message)
  end

  def test_a_syntax_error_is_still_the_error_of_the_alibi_file
    error = assert_raises(Alibi::Error) { Alibi::AlibiFile.parse(%(files "lib\npattern "x"\n)) }

    assert_match(/\(1:\d+\)\z/, error.message)
  end
end
