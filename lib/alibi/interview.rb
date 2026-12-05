# frozen_string_literal: true

module Alibi
  class Interview
    QUESTIONS = {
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
    private_constant(:QUESTIONS)

    def initialize(request)
      @request = request
      name = FileWord.new(request.alibi_file)
      instead = "fix the code so that #{request.address} no longer matches, and run alibi #{name} to check it"
      @questions = QUESTIONS.map { |question, text| Question.new(question.to_s, text.chomp, instead:) }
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
      count = @questions.size
      "alibi add asks #{count} questions before it writes an alibi for #{@request.address}, one at a time. " \
        "Question #{index + 1} of #{count}"
    end

    private def command
      given = files.map { |question, path| "#{question.flag} #{ShellWord.new(path)}" }
      ["alibi add", FileWord.new(@request.alibi_file), ShellWord.new(@request.address.to_s), *given].join(" ")
    end
  end
end
