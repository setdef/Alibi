# frozen_string_literal: true

require "format_one_file"
require "schema_file"
require "test_helper"

module Alibi
  class SchemaValuesTest < Minitest::Test
    include FormatOneFile

    PATHS = [
      "lib/a.rb",
      "lib/**/*.rb",
      "a..b/..c",
      "...",
      "a/.../b",
      ".config/x",
      "a~b",
      "dir\\a.rb",
      "ab:c",
      "",
      "/lib/a.rb",
      "\\\\host\\share",
      "~/a.rb",
      "C:\\a.rb",
      "c:a.rb",
      "..",
      "../a",
      "a/..",
      "a\\..\\b",
      "a/../b",
      "a\nb",
      "a\n/../b",
      "a\u0000b",
    ].freeze
    TEXTS = [
      "x",
      "  x\n",
      "\n\ny",
      "",
      " ",
      " \t\r\n ",
      "\f\v",
    ].freeze
    private_constant(:PATHS, :TEXTS)

    def test_gives_each_value_the_type_that_alibi_writes
      SchemaFile.nodes.each do |node|
        value = written[/^ *#{node.name} (.)/, 1]

        assert_equal(node.type == "number", value.match?(/\d/), node.name)
      end
    end

    def test_accepts_the_format_version_that_alibi_writes
      assert_equal(Formats::WRITTEN, SchemaFile.top.node("format").enum)
    end

    def test_accepts_each_path_that_alibi_accepts_for_a_glob_and_for_an_alibi
      [SchemaFile.top.node("files"), SchemaFile.top.node("alibi")].each do |node|
        PATHS.each do |path|
          assert_equal(ProjectPath.new(path).refusal.nil?, node.accepts?(path), "#{node.name} #{path.inspect}")
        end
      end
    end

    def test_accepts_each_about_and_answer_that_is_not_blank
      nodes = [SchemaFile.top.node("about"), *SchemaFile.alibi.named("tried", "evidence", "unfixable", "reason")]
      nodes.product(TEXTS).each do |node, text|
        blank = BlankAnswers.new({ reason: text }).refusal

        assert_equal(blank.nil?, node.accepts?(text), "#{node.name} #{text.inspect}")
      end
    end

    def test_refuses_the_empty_snippet_as_alibi_does
      assert_raises(Error) { Snippet.new("") }
      refute(SchemaFile.alibi.node("snippet").accepts?(""))
    end

    def test_refuses_the_empty_pattern_as_alibi_does
      assert_raises(Error) { Pattern.new("") }
      refute(SchemaFile.top.node("pattern").accepts?(""))
    end

    def test_accepts_the_ids_and_the_seal_that_alibi_writes
      ids = written.scan(/^    id "(.*)"$/).flatten
      seal = written[/^seal "(.*)"$/, 1]

      assert_equal(3, ids.grep(SchemaFile.alibi.node("id").regexp).size)
      assert(SchemaFile.top.node("seal").accepts?(seal))
    end

    def test_counts_occurrences_from_one_as_alibi_does
      least = SchemaFile.alibi.node("occurrence").least

      assert(AlibiFile::Refusal.new(path: "a", answers: {}, occurrence: least - 1).message)
      refute(AlibiFile::Refusal.new(path: "a", answers: {}, occurrence: least).message)
    end
  end
end
