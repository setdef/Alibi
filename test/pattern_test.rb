# frozen_string_literal: true

require "test_helper"

class PatternTest < Minitest::Test
  def test_finds_each_match_with_its_line
    assert_equal(
      ["app.rb:1: x = 1 # TODO", "app.rb:3: z = 3 # TODO: later"],
      matches("TODO", "x = 1 # TODO\ny = 2\nz = 3 # TODO: later\n")
    )
  end

  def test_finds_nothing_in_a_file_without_a_match
    assert_empty(matches("TODO", "done\n"))
  end

  def test_a_match_can_span_lines_and_is_on_the_line_where_it_starts
    assert_equal(["app.rb:2: begin"], matches("begin\\nrescue", "a\nbegin\nrescue\nend\n"))
  end

  def test_a_pattern_spans_a_crlf_line_break_as_it_spans_lf
    assert_equal(["app.rb:1: begin"], matches("begin\\nrescue", "begin\r\nrescue\r\n"))
  end

  def test_lookaround_is_allowed
    assert_equal(["app.rb:2: deny(y)"], matches("(?<=deny)\\(", "allow(x)\ndeny(y)\n"))
  end

  def test_an_invalid_regexp_is_an_error
    error = assert_raises(Alibi::Error) { Alibi::Pattern.new("TO(DO") }

    assert_match(/\Athe pattern isn't a valid Ruby regexp: /, error.message)
  end

  def test_a_regexp_that_ruby_cannot_match_in_linear_time_is_an_error
    error = assert_raises(Alibi::Error) { Alibi::Pattern.new("(a)\\1") }

    assert_equal(
      "Ruby can't match the pattern /(a)\\1/ in linear time, so it could hang Alibi. Common causes are a " \
        "back-reference, a conditional, or an absence operator; a capture, an atomic group, or a possessive " \
        "quantifier, when it is inside a lookahead; and nested repetitions with large counts, such as " \
        "(?:a{1000}){1000}. Write the pattern without them",
      error.message
    )
  end

  # A cause in the message that this Ruby accepts would send its reader to rewrite the wrong part.
  def test_ruby_refuses_a_pattern_for_each_cause_that_the_message_gives
    [
      "(a)\\1", "(a)?(?(1)b|c)", "(?~ab)c", "(?=(a))b", "(?=(?>a))b", "(?=a*+b)c", "(?:a{1000}){1000}"
    ].each do |source|
      error = assert_raises(Alibi::Error, source) { Alibi::Pattern.new(source) }

      assert_includes(error.message, "in linear time", source)
    end
  end

  def test_a_nested_quantifier_and_a_capture_inside_a_lookbehind_are_allowed
    ["(a+)+", "(?<=(a))b"].each do |source|
      assert_equal(Regexp.new(source).inspect, Alibi::Pattern.new(source).to_s)
    end
  end

  def test_a_lookahead_that_holds_a_quantifier_and_more_is_allowed
    [
      '^(?!\s*#).*\bstale\b',
      '^(?![ \t]*#).*\bstale\b',
      '^(?![^\S\n]*#).*\bstale\b',
      '^(?![ \t]*\*)[^\n]*eslint-disable',
    ].each do |source|
      assert_equal(Regexp.new(source).inspect, Alibi::Pattern.new(source).to_s)
    end
  end

  def test_a_lookahead_without_a_quantifier_followed_by_more_is_allowed
    ['^(?!#).*\bstale\b', "(?!a*)b", '^[ \t]*+(?!#).*\bstale\b'].each do |source|
      assert_equal(Regexp.new(source).inspect, Alibi::Pattern.new(source).to_s)
    end
  end

  def test_a_lookahead_leaves_out_the_lines_that_are_comments
    text = "stale\n  # stale\nx = stale\n\t stale y\n"

    assert_equal(
      ["app.rb:1: stale", "app.rb:3: x = stale", "app.rb:4: \t stale y"],
      matches('^(?![ \t]*#).*\bstale\b', text)
    )
  end

  def test_a_pattern_that_can_match_empty_text_is_an_error
    ["a*", "^", "$", "x?", "", "(?:a|)", "\\z"].each do |source|
      error = assert_raises(Alibi::Error, source) { Alibi::Pattern.new(source) }

      assert_equal(
        "the pattern #{Regexp.new(source).inspect} can match empty text, so it would match at every position of " \
          "every file: write it so that every match has at least one character",
        error.message
      )
    end
  end

  def test_a_pattern_that_needs_a_character_is_allowed
    ["a+", "^x", "(?<=a)b", "\\bTODO\\b", "\\A\\s+\\z"].each do |source|
      assert_equal(Regexp.new(source).inspect, Alibi::Pattern.new(source).to_s)
    end
  end

  def test_stops_after_its_timeout
    pattern = Alibi::Pattern.new("\\A(?:a|b)+\\z", timeout: 0.000_001)

    assert_raises(Alibi::Error) { pattern.matches(Alibi::ProjectFile.new("big.txt", "#{'ab' * 500_000}x")) }
  end

  def test_shows_as_a_regexp_literal
    assert_equal("/TODO:/", Alibi::Pattern.new("TODO:").to_s)
  end

  private def matches(source, text)
    Alibi::Pattern.new(source).matches(Alibi::ProjectFile.new("app.rb", text)).map(&:to_s)
  end
end
