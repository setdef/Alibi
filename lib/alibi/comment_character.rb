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
      # With a fixed `#`, saving an old answer untouched would drop its Markdown headings, and the new seal would hide
      # the loss.
      CANDIDATES.find { |character| free?(character) } || raise(NoCommentCharacter, CANDIDATES.join(" "))
    end

    private def free?(character)
      @answers.none? { |answer| answer.marked_with?(character) }
    end
  end
end
