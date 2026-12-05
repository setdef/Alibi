# frozen_string_literal: true

module Alibi
  class UnchangedAnswers < Error
    def initialize(said)
      flags = Series.new(Questions.flags, conjunction: "or")
      super(
        "no answer of #{said} changed, so nothing was written: give one of #{flags} a file with an answer that " \
          "differs from the one it has, or leave the alibi as it is"
      )
    end
  end
end
