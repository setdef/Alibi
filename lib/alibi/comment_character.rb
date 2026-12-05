# frozen_string_literal: true

module Alibi
  class CommentCharacter
    CANDIDATES = %w[# ; @ ! $ % ^ & | :].freeze
    private_constant(:CANDIDATES)

    def initialize(texts)
      @answers = texts.map { |text| Answer.new(text, source: "the editor's file") }
      freeze
    end

    def to_s
      CANDIDATES.find { |character| free?(character) } || raise(NoCommentCharacter, CANDIDATES.join(" "))
    end

    private def free?(character)
      @answers.none? { |answer| answer.marked_with?(character) }
    end
  end
end
