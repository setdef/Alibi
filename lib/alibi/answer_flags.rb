# frozen_string_literal: true

module Alibi
  class AnswerFlags
    def initialize(parsed)
      @parsed = parsed
      freeze
    end

    def refusal(name)
      return if flags_given.empty?

      "#{Series.new(flags_given)} can't be used with no match, since a file of answers is for one match: name the " \
        "match, as alibi add #{FileWord.new(name)} PATH:LINE, or give no file of answers to walk each match with no " \
        "alibi"
    end

    private def flags_given
      flags = Questions.new(instead: "fix the code").map(&:flag)
      flags.select { |flag| @parsed.flag?(flag.delete_prefix("--")) }
    end
  end
end
