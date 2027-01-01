# frozen_string_literal: true

require "kdl_characters"
require "test_helper"

module Alibi
  class CanonicalFormRawTest < Minitest::Test
    Form = CanonicalForm
    PATTERNS = [
      '#\s*rubocop\s*:\s*(disable|todo)\b',
      '"quoted"',
      'a"#b',
      'a"##b "# c',
      '"',
      '"#',
      '""',
      '""x',
      '"x""',
      "",
      " leading and trailing ",
      "tab\there",
      'back\\slash \n \u{41} \\',
      "café あ \u{1F600}",
      "{ } ; = // /* */",
    ].freeze
    public_constant(:Form, :PATTERNS)

    def test_writes_a_one_line_raw_string_that_reads_as_ruby_reads_it
      assert_equal(
        %(pattern #"#\\s*rubocop\\s*:\\s*(disable|todo)\\b"#\n),
        written('#\s*rubocop\s*:\s*(disable|todo)\b')
      )
    end

    def test_writes_a_pattern_that_holds_nothing
      assert_equal(%(pattern #""#\n), written(""))
    end

    def test_fences_the_string_with_one_hash_when_the_text_holds_a_quote_and_no_hash
      assert_equal(%(pattern #"a"b" "#\n), written(%(a"b" )))
    end

    def test_fences_the_string_with_a_second_hash_when_the_text_holds_a_quote_and_a_hash
      assert_equal(%(pattern ##"a"#b"##\n), written(%(a"#b)))
    end

    def test_fences_the_string_with_as_many_hashes_as_the_longest_run_after_a_quote_needs
      assert_equal(%(pattern ####"a"## b"### c"#"####\n), written(%(a"## b"### c"#)))
    end

    def test_writes_a_pattern_of_several_lines_as_a_multi_line_raw_string
      assert_equal(%(pattern #"""\n    a\n      b\n    """#\n), written("a\n  b"))
    end

    def test_writes_a_pattern_that_holds_a_character_kdl_refuses_as_a_multi_line_string_with_escapes
      assert_equal(%(pattern """\n    a\\u{0}b\n    """\n), written("a\u{0}b"))
    end

    def test_writes_a_pattern_that_starts_with_two_quotes_as_a_multi_line_raw_string
      assert_equal(%(pattern #"""\n    ""x"\n    """#\n), written('""x"'))
    end

    def test_writes_a_pattern_of_one_quote_as_a_multi_line_string_with_escapes
      assert_equal(%(pattern """\n    \\"\n    """\n), written('"'))
    end

    def test_writes_a_pattern_that_starts_with_one_quote_on_one_line
      assert_equal(%(pattern #""x""#\n), written('"x"'))
    end

    def test_refuses_text_that_is_not_utf8
      assert_raises(Error) { Form::Raw.new("bad\xFF") }
    end

    def test_what_it_writes_parses_back_to_the_same_pattern_for_every_kind_of_pattern
      PATTERNS.each { |pattern| assert_equal(pattern, parsed_value(pattern), "the pattern #{pattern.inspect}") }
    end

    def test_what_it_writes_parses_back_to_the_same_pattern_around_each_character_kdl_refuses_or_reads_as_a_line_break
      [*KdlCharacters::REFUSED, *KdlCharacters::LINE_BREAKS, "\n"].each do |character|
        ["a#{character}b", character].each { |pattern| assert_equal(pattern, parsed_value(pattern)) }
      end
    end

    private def parsed_value(text)
      AlibiFile::KdlReader.new(written(text)).nodes.first.get(0).as_string
    end

    private def written(text)
      Form.new([[Form::Node.new("pattern", [Form::Raw.new(text)])]]).to_s
    end
  end
end
