# frozen_string_literal: true

module Alibi
  class BlankAnswers
    ADVICE = {
      about: "say what the alibi file bans, and why the project bans it",
      tried: "say what was tried, to fix the code instead",
      evidence: "say what shows that the match is necessary here",
      unfixable: "say why no fix of the code can remove the match",
      reason: "say why its match is necessary here, for a reader who wasn't there",
    }.freeze
    private_constant(:ADVICE)

    def initialize(answers)
      @answers = answers
      freeze
    end

    def refusal
      # An answer has nothing in it by the rule that stops a command when a question gets none.
      blank = @answers.find { |_question, text| Answer.new(text, source: "an alibi's answer").empty? }
      name, = blank
      "has a blank #{name}: #{ADVICE[name]}" if name
    end
  end
end
