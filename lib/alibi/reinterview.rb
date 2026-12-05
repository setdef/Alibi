# frozen_string_literal: true

module Alibi
  class Reinterview
    def initialize(request, answers, subject:)
      @answers = answers
      name = FileWord.new(request.alibi_file)
      id = request.id
      instead = "run alibi amend #{name} #{id} again with an answer, " \
        "or take the alibi out with alibi remove #{name} #{id}"
      @questions = Questions.new(instead:, answers:, subject:)
      @request = request
      freeze
    end

    def files
      @questions.files_in(@request)
    end

    def answers(answers)
      @questions.to_h { |question| [question.to_s.to_sym, asked(answers, question)] }
    end

    private def asked(answers, question)
      answers.ask(question)
    rescue Unanswered
      # No flag names a file and no one can answer in an editor, so the answer stays as it was.
      @answers[question.to_s.to_sym].to_s
    end
  end
end
