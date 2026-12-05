# frozen_string_literal: true

module Alibi
  class AddingMatch
    def initialize(request, asking:)
      @request = request
      @asking = asking
      freeze
    end

    def addition(excusing)
      excusing.addition(@request.address) { |match| answered(match) }
    end

    private def answered(match)
      interview = Interview.new(@request, subject: match.to_s)
      interview.answers(@asking.answers(interview.files, input: @request.input?))
    end
  end
end
