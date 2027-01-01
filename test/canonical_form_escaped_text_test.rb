# frozen_string_literal: true

require "kdl_characters"
require "test_helper"

module Alibi
  class CanonicalFormEscapedTextTest < Minitest::Test
    Form = CanonicalForm
    public_constant(:Form)

    def test_writes_a_text_that_holds_a_character_kdl_refuses_as_a_multi_line_string_with_escapes
      assert_equal(%(about """\n    a\\u{202E}b\\u{0}\n    c\n    """\n), written("a\u{202E}b\u{0}\nc"))
    end

    def test_escapes_a_backslash_and_a_quote_in_a_multi_line_string_with_escapes
      assert_equal(%(about """\n    x\\\\y \\"q\\" \\"\\"\\"\\u{7F}\n    """\n), written(%(x\\y "q" """\u{7F})))
    end

    def test_writes_a_cr_that_a_lf_follows_as_an_escape_and_a_line_break
      assert_equal(%(about """\n    a\\u{D}\n    b\n    """\n), written("a\r\nb"))
    end

    def test_keeps_an_empty_line_empty_in_a_multi_line_string_with_escapes
      assert_equal(%(about """\n    a\\u{0}\n\n    b\n    """\n), written("a\u{0}\n\nb"))
    end

    def test_escapes_each_character_of_a_line_that_holds_only_whitespace
      assert_equal(%(about """\n    a\n    \\u{20}\\u{9}\\u{A0}\n    b\n    """\n), written("a\n \t\u{A0}\nb"))
    end

    def test_writes_the_line_of_whitespace_that_ends_a_text_with_escapes
      assert_equal(%(about """\n    a\n    \\u{20}\n    """\n), written("a\n "))
    end

    def test_keeps_trailing_whitespace_of_a_line_that_holds_other_text_in_a_string_with_escapes
      assert_equal(%(about """\n    a \t\\u{0}  \n    """\n), written("a \t\u{0}  "))
    end

    def test_writes_a_text_of_one_level_down_with_escapes_at_its_indent
      child = Form::Node.new("snippet", [Form::Text.new("a\u{0}\nb")])
      document = Form.new([[Form::Node.new("alibi", [], [child])]])

      assert_equal(%(alibi {\n    snippet """\n        a\\u{0}\n        b\n        """\n}\n), document.to_s)
    end

    def test_what_it_writes_holds_no_character_kdl_refuses_or_reads_as_a_line_break
      [*KdlCharacters::REFUSED, *KdlCharacters::LINE_BREAKS].each do |character|
        assert_empty(written("a#{character}b").delete("\n").scan(/[^\x20-\x7E]/), "the character #{character.ord}")
      end
    end

    def test_what_it_writes_parses_back_to_the_same_text_around_each_character_kdl_refuses_or_reads_as_a_line_break
      [*KdlCharacters::REFUSED, *KdlCharacters::LINE_BREAKS].each do |character|
        [character, "a#{character}b", "a \n#{character}", "#{character}\n", "a#{character}  \n\n  b"].each do |text|
          assert_equal(text, parsed_value(text), "the text #{text.inspect}")
        end
      end
    end

    def test_what_it_writes_parses_back_to_the_same_text_for_each_whitespace_character_alone_on_a_line
      KdlCharacters::WHITESPACE.each do |character|
        [character, "a\n#{character}\nb", "#{character}#{character}\na", "a\n#{character}"].each do |text|
          assert_equal(text, parsed_value(text), "the text #{text.inspect}")
        end
      end
    end

    def test_leaves_the_characters_beside_those_that_kdl_refuses_in_a_raw_string
      KdlCharacters::BESIDE.each do |character|
        assert_equal(%(about #"""\n    a#{character}b\n    """#\n), written("a#{character}b"))
      end
    end

    private def parsed_value(text)
      AlibiFile::KdlReader.new(written(text)).nodes.first.get(0).as_string
    end

    private def written(text)
      Form.new([[Form::Node.new("about", [Form::Text.new(text)])]]).to_s
    end
  end
end
