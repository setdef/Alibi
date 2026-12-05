# frozen_string_literal: true

module Alibi
  class Unanswered < Error
    STANDARD_INPUT = ", with - for standard input"
    private_constant(:STANDARD_INPUT)

    def initialize(question, cause, remedies)
      @question = question
      @cause = cause
      @remedies = remedies
      super("`#{question}` has no answer, since #{cause}: #{remedied("pass #{question.flag} PATH")}#{STANDARD_INPUT}")
    end

    def next_question(heading, command)
      question = @question
      answer = remedied("write the answer in a file and run #{command} #{question.flag} PATH")
      NextQuestion.new(
        "#{heading}, `#{question}`, has no answer yet, since #{@cause}:",
        *question.shown,
        "to answer it, #{answer}#{STANDARD_INPUT}",
        question.how_to_stop
      )
    end

    private def remedied(last)
      [*@remedies, last].join(", or ")
    end
  end
end
