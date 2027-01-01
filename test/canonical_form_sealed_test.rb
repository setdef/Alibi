# frozen_string_literal: true

require "sealed_example"
require "test_helper"

module Alibi
  class CanonicalFormSealedTest < Minitest::Test
    Form = CanonicalForm
    KINDS = {
      about: Form::Text,
      snippet: Form::Text,
      tried: Form::Text,
      evidence: Form::Text,
      reason: Form::Text,
      files: Form::Quoted,
      pattern: Form::Raw,
      alibi: Form::Quoted,
    }.freeze
    public_constant(:Form, :KINDS)

    def test_writes_the_alibi_file_that_the_design_shows_from_the_values_in_it
      assert_equal(SealedExample::FILE, example_form.sealed)
    end

    def test_writes_the_text_above_the_seal_of_the_example_without_it
      assert_equal(SealedExample::ABOVE.delete_suffix("\n"), example_form.to_s)
    end

    def test_seals_the_last_block_after_a_blank_line
      sealed = Form.new([[Form::Node.new("files", [Form::Quoted.new("**/*.rb")])]]).sealed

      assert_equal(%(files "**/*.rb"\n\nseal "#{Seal.new(%(files "**/*.rb"\n\n))}"\n), sealed)
    end

    def test_what_it_seals_is_a_file_whose_seal_matches
      assert_equal(:matches, SealedFile.new(example_form.sealed).state)
    end

    def test_what_it_seals_is_a_file_that_the_reader_accepts_with_the_seal_as_its_last_node
      nodes = AlibiFile::KdlReader.new(example_form.sealed).nodes

      assert_equal(%w[format about files pattern alibi seal], nodes.map { |node| node.name.value })
    end

    private def example_form
      parsed = AlibiFile::KdlReader.new(SealedExample::FILE).nodes
      header_lines = SealedExample::FILE.lines.first(4)
      header = header_lines.map { |line| Form::Comment.new(line.delete_prefix("// ").chomp) }
      top_nodes = parsed.first(5)
      format, *settings, alibi = top_nodes.map { |node| written(node) }
      Form.new([[*header, format], settings, [alibi]])
    end

    private def written(node)
      name = node.name.value
      arguments = node.entries.map { |entry| argument(name, entry.value) }
      Form::Node.new(name, arguments, (node.children&.nodes || []).map { |child| written(child) })
    end

    private def argument(name, value)
      return Form::Number.new(value.as_integer) if value.as_integer

      KINDS[name.to_sym].new(value.as_string)
    end
  end
end
