# frozen_string_literal: true

require "test_helper"

# What the reader of alibi files gives, and refuses, apart from the faults of the kdl gem, 2.2.0, that
# AlibiFileKdlFaultsTest records.
class KdlReaderTest < Minitest::Test
  def test_gives_the_nodes_at_the_top_of_the_document
    nodes = reader(%(files "a"\npattern "x"\nalibi "b" {\n  reason "r"\n}\n)).nodes

    assert_equal(%w[files pattern alibi], nodes.map { |node| node.name.value })
  end

  def test_reads_bytes_as_utf8
    nodes = reader(%(files "é"\n).b).nodes

    assert_equal("é", nodes.first.get(0).as_string)
  end

  def test_refuses_text_that_is_not_utf8
    error = assert_raises(Alibi::Error) { reader(%(files "\xFF"\n).b).nodes }

    assert_equal("the alibi file isn't UTF-8 text", error.message)
  end

  def test_says_a_syntax_error_by_its_first_fault_and_where_it_starts
    error = assert_raises(Alibi::Error) { reader("a\nnode {\n").nodes }

    assert_equal("No closing '}' for child block (2:6)", error.message)
  end

  def test_says_the_place_of_a_fault_at_the_end_of_a_text_with_no_final_line_break
    error = assert_raises(Alibi::Error) { reader("a\nnode (").nodes }

    assert_equal("invalid contents inside type annotation (2:7)", error.message)
  end

  # ferro-kdl catches a panic inside the kdl crate and raises its own error, which no input is known to cause, so the
  # test stands in for the parse.
  def test_a_failure_inside_ferro_kdl_is_an_error_with_its_message
    panicking = Object.new
    panicking.define_singleton_method(:parse) { |_text| raise(Ferro::Kdl::Error, "kdl panicked: out of range") }

    error = assert_raises(Alibi::Error) { Alibi::AlibiFile::KdlReader.new("a", document: panicking).nodes }

    assert_equal("ferro-kdl failed to read the alibi file: kdl panicked: out of range", error.message)
  end

  private def reader(source)
    Alibi::AlibiFile::KdlReader.new(source)
  end
end
