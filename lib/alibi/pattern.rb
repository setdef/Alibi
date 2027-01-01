# frozen_string_literal: true

module Alibi
  class Pattern
    TIMEOUT = 2.0
    private_constant(:TIMEOUT)

    def initialize(source, timeout: TIMEOUT)
      @regexp = compile(source, timeout)
      refuse_empty_matches
      refuse_superlinear
    end

    def matches(file)
      file.matches(@regexp)
    end

    def source
      # Regexp gives US-ASCII for an ASCII pattern, and CanonicalForm refuses any text that isn't labeled UTF-8.
      @regexp.source.encode(Encoding::UTF_8)
    end

    def to_s
      @regexp.inspect
    end

    private def refuse_empty_matches
      return unless @regexp.match?("")

      raise(
        Error,
        "the pattern #{self} can match empty text, so it would match at every position of every file: " \
          "write it so that every match has at least one character"
      )
    end

    private def refuse_superlinear
      # The timeout alone would make the verdict depend on the computer's speed. RE2 has no lookaround, which patterns
      # for a comment often need.
      return if Regexp.linear_time?(@regexp)

      raise(
        Error,
        "Ruby can't match the pattern #{self} in linear time, so it could hang Alibi. Common causes are a " \
          "back-reference, a conditional, or an absence operator; a capture, an atomic group, or a possessive " \
          "quantifier, when it is inside a lookahead; and nested repetitions with large counts, such as " \
          "(?:a{1000}){1000}. Write the pattern without them"
      )
    end

    private def compile(source, timeout)
      Regexp.new(source, timeout:)
    rescue RegexpError => e
      raise(Error, "the pattern isn't a valid Ruby regexp: #{e.message}")
    end
  end
end
