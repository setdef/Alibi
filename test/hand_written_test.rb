# frozen_string_literal: true

require "test_helper"

# What Alibi says of an alibi file with no `format` node, which someone wrote by hand.
class HandWrittenTest < Minitest::Test
  TEXT = %(files "lib/**/*.rb"\npattern "TODO"\n)
  EXAMPLES = File.expand_path("../examples/alibi", __dir__)
  private_constant(:TEXT, :EXAMPLES)

  def test_an_alibi_file_with_no_format_node_is_an_error_that_says_how_to_create_it_anew
    error = assert_raises(Alibi::Error) { Alibi::AlibiFile.parse(TEXT, name: "todos.kdl") }

    assert_equal(
      "was written by hand, and Alibi reads only an alibi file that it wrote and sealed: " \
        "move it aside, run alibi init todos.kdl --files GLOB " \
        "--pattern REGEX with its glob and pattern, then run alibi add todos.kdl, which walks each match",
      error.message
    )
  end

  def test_a_copy_of_an_example_is_told_to_start_from_the_example_with_its_name
    copy = File.binread(File.join(EXAMPLES, "rubocop-disable-never.kdl"))
    error = assert_raises(Alibi::Error) { Alibi::AlibiFile.parse(copy, name: ".config/alibi/rubocop.kdl") }

    assert_equal(
      "was written by hand, and Alibi reads only an alibi file that it wrote and sealed: move it aside, run " \
        "alibi init .config/alibi/rubocop.kdl --example rubocop-disable-never, " \
        "then run alibi add .config/alibi/rubocop.kdl, which walks each match",
      error.message
    )
  end

  def test_an_example_is_known_by_its_glob_and_its_pattern_and_not_by_the_name_of_the_file
    copy = File.binread(File.join(EXAMPLES, "ts-ignore-never.kdl"))
    error = assert_raises(Alibi::Error) { Alibi::AlibiFile.parse(copy, name: "rubocop-disable-never.kdl") }

    assert_includes(error.message, "alibi init rubocop-disable-never.kdl --example ts-ignore-never, then")
  end

  def test_a_copy_of_an_example_with_another_glob_or_pattern_is_told_to_give_its_own
    copy = File.binread(File.join(EXAMPLES, "ts-ignore-never.kdl"))
    other_glob = copy.sub(/^files .*$/, 'files "src/**/*.ts"')
    other_pattern = copy.sub(/^pattern .*$/, 'pattern "x"')

    [other_glob, other_pattern].each do |text|
      error = assert_raises(Alibi::Error) { Alibi::AlibiFile.parse(text, name: "todos.kdl") }

      assert_includes(error.message, "run alibi init todos.kdl --files GLOB --pattern REGEX with its glob")
    end
  end

  def test_a_file_with_no_glob_or_pattern_of_its_own_is_told_to_give_them_too
    ["files 1\npattern 2\n", %(files "lib/**/*.rb"\n), %(pattern "TODO"\n)].each do |text|
      error = assert_raises(Alibi::Error) { Alibi::AlibiFile.parse(text, name: "todos.kdl") }

      assert_includes(error.message, "run alibi init todos.kdl --files GLOB --pattern REGEX with its glob")
    end
  end

  def test_names_the_first_of_several_examples_that_have_the_glob_and_the_pattern
    message = Alibi::HandWritten.new("todos.kdl", %w[first second]).to_s

    assert_includes(message, "alibi init todos.kdl --example first, then run alibi add todos.kdl")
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
