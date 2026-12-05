# frozen_string_literal: true

module Alibi
  class Questions
    include Enumerable

    TEXTS = {
      tried: <<~TEXT,
        What did you try, to fix the code so that it no longer matches?
        Name each change you made, and what went wrong with it.
        If you haven't tried one, stop here and try one first.
      TEXT
      evidence: <<~TEXT,
        What shows that the match is necessary at its place?
        Give what a reviewer can check without you: an issue, a measurement, a failing test, or a document, with its link or path.
        If nothing shows it, stop here and fix the code.
      TEXT
      unfixable: <<~TEXT,
        Why can no change to the code remove the match?
        Say what blocks each fix you tried, such as an API that the project can't change, or a rule from outside it.
        A fix that is slow or hard is still a fix: if that is all that stands in the way, stop here and make it.
      TEXT
      reason: <<~TEXT,
        Why is the match necessary at its place?
        Write it for a reviewer who wasn't there: they read it in the diff of the alibi file, and again whenever the code around the match changes, since the alibi then stops excusing it.
      TEXT
    }.freeze
    private_constant(:TEXTS)

    def self.flags
      # The flags don't depend on the words that stop a question, so any words will do.
      new(instead: "").map(&:flag)
    end

    def initialize(instead:, answers: {}, subject: "")
      @questions = TEXTS.map do |name, text|
        Question.new(name.to_s, text.chomp, instead:, answer: answers.fetch(name, ""), subject:)
      end
      freeze
    end

    def each(&)
      @questions.each(&)
    end

    def files_in(request)
      to_h { |question| [question, request.option("#{question}-file")] }
        .compact
    end
  end
end
