# frozen_string_literal: true

module Alibi
  class Amendment
    def self.for(alibi_file, id)
      # What a list shows of the alibi, from which each answer is its lines joined as they were written.
      _digits, _path, _snippet, answers = alibi_file.listed_among(Set.new([id])).first
      old = answers.to_h { |question, lines| [question.to_sym, lines.join("\n")] }
      new(alibi_file, id, old, old)
    end

    def initialize(alibi_file, id, old, answers)
      @alibi_file = alibi_file
      @id = id
      @old = old
      @answers = answers
      freeze
    end

    def answers
      @answers.dup
    end

    def with(answers)
      Amendment.new(@alibi_file, @id, @old, answers)
    end

    def alibi_file
      raise(Error, unchanged) if changed_names.empty?

      @alibi_file.amending(@id, @answers)
    end

    def said
      "the alibi #{shown}"
    end

    def subject
      digits, path, snippet, answers = listed
      ListedAlibi.new(digits, path, snippet, answers).heading
    end

    def changed
      Series.new(changed_names).to_s
    end

    private def changed_names
      @answers.keys.reject { |question| @answers[question] == @old[question] }
    end

    private def shown
      listed.first
    end

    private def listed
      @alibi_file.listed_among(Set.new([@id])).first
    end

    private def unchanged
      "no answer of #{said} changed, so nothing was written: give an answer that differs from the one it has, or " \
        "leave the alibi as it is"
    end
  end
end
