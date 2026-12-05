# frozen_string_literal: true

module Alibi
  class NoCommentCharacter < Error
    def initialize(characters)
      super(
        "a line of the text that the editor's file starts with starts with each of #{characters}, so no character " \
          "is left to mark a comment line"
      )
    end
  end
end
