# frozen_string_literal: true

module Alibi
  class Interview
    def initialize(request)
      @request = request
      name = FileWord.new(request.alibi_file)
      instead = "fix the code so that #{request.address} no longer matches, and run alibi #{name} to check it"
      @questions = Questions.new(instead:)
      freeze
    end

    def files
      @questions.to_h { |question| [question, @request.option("#{question}-file")] }
        .compact
    end

    def answers(answers)
      @questions.each_with_index.to_h { |question, index| [question.to_s.to_sym, asked(answers, question, index)] }
    end

    private def asked(answers, question, index)
      answers.ask(question)
    rescue Unanswered => e
      raise(e.next_question(heading(index), command))
    end

    private def heading(index)
      count = @questions.count
      "alibi add asks #{count} questions before it writes an alibi for #{@request.address}, one at a time. " \
        "Question #{index + 1} of #{count}"
    end

    private def command
      given = files.map { |question, path| question.given(path) }
      ["alibi add", FileWord.new(@request.alibi_file), ShellWord.new(@request.address.to_s), *given].join(" ")
    end
  end
end
