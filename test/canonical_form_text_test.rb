# frozen_string_literal: true

require "kdl_characters"
require "test_helper"

module Alibi
  class CanonicalFormTextTest < Minitest::Test
    Form = CanonicalForm
    TEXTS = [
      "one line",
      "two\nlines",
      "",
      "\n",
      "\n\n",
      "a\n",
      "\na",
      "a\n\nb",
      "  indented\n\tby a tab\n    deeper",
      "trailing space \nand tab\t",
      "back\\slash \\n \\u{41} \\",
      %(a """# b),
      %(a """## b """# c),
      '""""#',
      %("""),
      %("a" ""b"" "#),
      "café あ \u{1F600}",
      "{ } ; = # // /* */ \\ ' \"",
    ].freeze
    public_constant(:Form, :TEXTS)

    def test_writes_a_multi_line_raw_string_with_the_text_one_level_deeper_than_its_node
      assert_equal(%(about #"""\n    first\n    second\n    """#\n), written("first\nsecond"))
    end

    def test_writes_the_text_of_a_child_node_one_level_deeper_than_that_node
      child = Form::Node.new("snippet", [Form::Text.new("def total\n  1\nend")])
      document = Form.new([[Form::Node.new("alibi", [], [child])]])

      assert_equal(
        %(alibi {\n    snippet #"""\n        def total\n          1\n        end\n        """#\n}\n),
        document.to_s
      )
    end

    def test_writes_an_empty_line_with_no_indent
      assert_equal(%(about #"""\n    a\n\n    b\n    """#\n), written("a\n\nb"))
    end

    def test_keeps_trailing_whitespace
      assert_equal(%(about #"""\n    a \t\n    """#\n), written("a \t"))
    end

    def test_keeps_a_backslash_as_typed
      assert_equal(%(about #"""\n    a\\nb \\u{1}\n    """#\n), written("a\\nb \\u{1}"))
    end

    def test_writes_the_line_break_that_ends_the_text_as_an_empty_last_line
      assert_equal(%(about #"""\n    a\n\n    """#\n), written("a\n"))
    end

    def test_writes_text_that_holds_nothing
      assert_equal(%(about #"""\n\n    """#\n), written(""))
    end

    def test_fences_the_string_with_one_hash_when_the_text_holds_no_three_quotes_and_a_hash
      assert_equal(%(about #"""\n    "a" ""b"" "# ""\n    """#\n), written(%("a" ""b"" "# "")))
    end

    def test_fences_the_string_with_a_second_hash_when_the_text_holds_three_quotes_and_a_hash
      assert_equal(%(about ##"""\n    a """# b\n    """##\n), written(%(a """# b)))
    end

    def test_fences_the_string_with_as_many_hashes_as_the_longest_run_after_three_quotes_needs
      assert_equal(%(about ####"""\n    """# """### """##\n    """####\n), written(%("""# """### """##)))
    end

    def test_fences_the_string_when_a_fourth_quote_comes_before_the_hash
      assert_equal(%(about ##"""\n    """"#\n    """##\n), written('""""#'))
    end

    def test_refuses_text_that_is_not_utf8
      assert_raises(Error) { Form::Text.new("bad\xFF") }
    end

    def test_what_it_writes_parses_back_to_the_same_text_for_every_kind_of_text
      TEXTS.each { |text| assert_equal(text, parsed_value(text), "the text #{text.inspect}") }
    end

    def test_what_it_writes_parses_back_for_a_text_one_level_down
      text = %(a """# b\n  trailing \n\nc)
      child = Form::Node.new("snippet", [Form::Text.new(text)])
      nodes = AlibiFile::KdlReader.new(Form.new([[Form::Node.new("alibi", [], [child])]]).to_s).nodes

      assert_equal(text, nodes.first.children.nodes.first.get(0).as_string)
    end

    private def parsed_value(text)
      AlibiFile::KdlReader.new(written(text)).nodes.first.get(0).as_string
    end

    private def written(text)
      Form.new([[Form::Node.new("about", [Form::Text.new(text)])]]).to_s
    end
  end
end
