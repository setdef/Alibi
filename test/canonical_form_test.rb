# frozen_string_literal: true

require "test_helper"

class CanonicalFormTest < Minitest::Test
  Form = Alibi::CanonicalForm

  # Each character that the kdl gem's tokenizer refuses anywhere (checked at 2.2.0), and each that it reads as a line
  # break other than LF.
  REFUSED = [
    "\u0000".."\u0008",
    "\u000E".."\u001F",
    "\u007F".."\u007F",
    "\u200E".."\u200F",
    "\u202A".."\u202E",
    "\u2066".."\u2069",
    "\uFEFF".."\uFEFF",
  ].flat_map(&:to_a).freeze
  LINE_BREAKS = ["\u000B", "\u000C", "\r", "\u0085", "\u2028", "\u2029"].freeze
  public_constant(:REFUSED, :LINE_BREAKS, :Form)

  def test_writes_a_node_with_its_arguments_on_one_line
    nodes = [Form::Node.new("format", [Form::Number.new(1)]), Form::Node.new("files", [Form::Quoted.new("**/*.rb")])]

    assert_equal(%(format 1\nfiles "**/*.rb"\n), written([nodes]))
  end

  def test_separates_the_blocks_by_one_blank_line
    first = [Form::Node.new("a", [Form::Number.new(1)])]
    second = [Form::Node.new("b", [Form::Number.new(2)])]

    assert_equal("a 1\n\nb 2\n", written([first, second]))
  end

  def test_writes_nothing_for_a_document_without_blocks
    assert_equal("", written([]))
  end

  def test_writes_the_children_of_a_node_four_spaces_for_each_level
    leaf = Form::Node.new("leaf", [Form::Number.new(-3)])
    branch = Form::Node.new("branch", [], [leaf])
    root = Form::Node.new("root", [Form::Quoted.new("x")], [branch])

    assert_equal(%(root "x" {\n    branch {\n        leaf -3\n    }\n}\n), written([[root]]))
  end

  def test_writes_a_comment_as_a_line_comment
    block = [Form::Comment.new("Alibi wrote this file."), Form::Comment.new(""), Form::Node.new("a", [])]

    assert_equal("// Alibi wrote this file.\n//\na\n", written([block]))
  end

  def test_writes_a_quoted_string_with_escapes_for_a_backslash_a_quote_and_a_line_break
    assert_equal(%("a\\\\b\\"c\\nd"), quoted(%(a\\b"c\nd)))
  end

  def test_writes_a_quoted_string_that_holds_nothing
    assert_equal('""', quoted(""))
  end

  def test_leaves_a_tab_and_other_text_in_a_quoted_string_as_it_is
    assert_equal(%("caf\u00E9\t#'"), quoted("caf\u00E9\t#'"))
  end

  def test_escapes_each_character_that_kdl_refuses_in_a_quoted_string
    REFUSED.each { |character| assert_equal(%("#{unicode_escape(character)}"), quoted(character)) }
  end

  def test_escapes_each_line_break_that_kdl_reads_in_a_quoted_string
    LINE_BREAKS.each { |character| assert_equal(%("#{unicode_escape(character)}"), quoted(character)) }
  end

  def test_leaves_the_characters_beside_those_that_kdl_refuses_alone
    beside = ["\t", " ", "~", "\u0080", "\u2027", "\u2030", "\u2065", "\u206A", "\uFEFE", "\uFF00"]

    beside.each { |character| assert_equal(%("#{character}"), quoted(character)) }
  end

  def test_refuses_text_that_is_not_utf8
    error = assert_raises(Alibi::Error) { quoted("bad\xFF") }

    assert_equal("can't write text that isn't UTF-8", error.message)
  end

  def test_refuses_text_that_is_not_labeled_as_utf8
    error = assert_raises(Alibi::Error) { quoted("plain".b) }

    assert_equal("can't write text that isn't UTF-8", error.message)
  end

  def test_refuses_a_name_that_makes_kdl_that_the_reader_would_refuse
    error = assert_raises(Alibi::Error) { written([[Form::Node.new("a{", [Form::Number.new(1)])]]) }

    assert_match(/\Athe KDL it wrote isn't valid: /, error.message)
  end

  def test_what_it_writes_parses_back_to_the_same_values_for_every_kind_of_quoted_text
    texts = ["plain", %(a\\b"c\nd), "tab\there", "", " leading and trailing ", *REFUSED, *LINE_BREAKS]

    texts.each { |text| assert_equal(text, parsed_value(Form::Quoted.new(text))) }
  end

  private def unicode_escape(character)
    "\\u{#{character.ord.to_s(16).upcase}}"
  end

  private def parsed_value(argument)
    Alibi::AlibiFile::KdlReader.new(written([[Form::Node.new("x", [argument])]])).nodes.first.arguments.first.value
  end

  private def quoted(text)
    written([[Form::Node.new("x", [Form::Quoted.new(text)])]]).delete_prefix("x ").chomp
  end

  private def written(blocks)
    Form.new(blocks).to_s
  end
end
