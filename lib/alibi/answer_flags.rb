# frozen_string_literal: true

module Alibi
  class AnswerFlags
    def initialize(parsed)
      @parsed = parsed
      freeze
    end

    def refusal(name)
      return if flags_given.empty?

      "#{Series.new(flags_given)} #{verb} one match, and this command line names none: name the match, as alibi add " \
        "#{FileWord.new(name)} PATH:LINE, or leave the flags out to walk each match with no alibi"
    end

    private def verb
      flags_given.one? ? "answers" : "answer"
    end

    private def flags_given
      flags = Questions.new(instead: "fix the code").map(&:flag)
      flags.select { |flag| @parsed.flag?(flag.delete_prefix("--")) }
    end
  end
end
