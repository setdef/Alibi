# frozen_string_literal: true

module Alibi
  class Answers
    STANDARD_INPUT = "-"
    private_constant(:STANDARD_INPUT)

    def initialize(files:, stdin:, folder:, otherwise:)
      @files = files
      @stdin = stdin
      @folder = folder
      @otherwise = otherwise
      refuse_two_from_standard_input
      freeze
    end

    def ask(question)
      answer = @files.key?(question) ? from(@files[question], question) : @otherwise.answer(question)
      raise(question.stopped) if answer.empty?

      answer.to_s
    end

    private def from(path, question)
      return Answer.new(@stdin.read, source: "standard input") if path == STANDARD_INPUT

      Answer.new(File.binread(File.absolute_path(path, @folder)), source: path)
    rescue SystemCallError => e
      raise(Error, "can't read #{path} for `#{question}`: #{SystemReason.new(e)}")
    end

    private def refuse_two_from_standard_input
      names = named_from_standard_input
      return if names.size < 2

      raise(Error, "only one answer can come from standard input, but each of #{Series.new(names)} names `-`")
    end

    private def named_from_standard_input
      from_standard_input = @files.select { |_question, path| path == STANDARD_INPUT }
      from_standard_input.keys.map { |question| "`#{question}`" }
    end
  end
end
