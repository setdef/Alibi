# frozen_string_literal: true

require "format_one_file"
require "schema_file"
require "test_helper"

# schemas/alibi-file.kdl-schema.kdl says which nodes an alibi file in format 1 holds, for tools other than Alibi.
# Alibi never reads it, so these tests hold its nodes to the ones Alibi reads and writes.
class SchemaTest < Minitest::Test
  include FormatOneFile

  def test_has_each_node_that_format_one_has_at_the_top
    assert_equal(allowed(resealed(written) { |above| "#{above}bogus\n" }), SchemaFile.top.names.sort)
  end

  def test_has_each_node_that_format_one_has_in_an_alibi
    text = resealed(written) { |above| above.sub(/^    id /, "    bogus\n    id ") }

    assert_equal(allowed(text), SchemaFile.alibi.names.sort)
  end

  def test_requires_each_node_that_alibi_refuses_a_file_without
    SchemaFile.nodes.select(&:required?).each do |node|
      assert_refused(without_or_twice(node, 0), "the schema requires #{node.name}")
    end
  end

  def test_allows_once_each_node_that_alibi_refuses_twice
    SchemaFile.nodes.select(&:once?).each do |node|
      assert_refused(without_or_twice(node, 2), "the schema allows one #{node.name}")
    end
  end

  def test_leaves_optional_the_nodes_that_alibi_reads_a_file_without
    bare = Alibi::AlibiFile.new(glob: Alibi::Glob.new("a"), pattern: Alibi::Pattern.new("x"), about: "Bans x.")
    text = Alibi::Formats.one.write(bare)

    assert_empty(Alibi::AlibiFile.parse(text).listed)
    optional = SchemaFile.nodes.filter_map { |node| node.name unless node.required? }

    assert_equal(%w[alibi occurrence], optional.sort!)
  end

  def test_bounds_every_node_but_alibi_to_one
    unbounded = SchemaFile.nodes.filter_map { |node| node.name unless node.once? }

    assert_equal(["alibi"], unbounded)
  end

  private def allowed(text)
    error = assert_raises(Alibi::Error) { Alibi::AlibiFile.parse(text) }
    list = error.message[/has only (.*)/, 1]
    names = list.scan(/`([^`]+)`/).map { |name, *| name }
    names.sort!
  end

  # The written file with the first node of +node+'s name left out, for 0 times, or written twice.
  private def without_or_twice(node, times)
    whole = /^ *#{node.name} (?:#"""\n.*?"""#|[^\n{]*(?:\{.*?^\})?)\n/m
    change = proc { |text| text.sub(whole) { |found| found * times } }
    return change.call(written) if node.name == "seal"

    resealed(written, &change)
  end

  private def assert_refused(text, message)
    assert_raises(Alibi::Error, message) { Alibi::AlibiFile.parse(text) }
  end
end
