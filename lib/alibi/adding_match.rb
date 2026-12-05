# frozen_string_literal: true

module Alibi
  class AddingMatch
    def initialize(request, asking:)
      @request = request
      @asking = asking
      freeze
    end

    def add(excusing)
      address = @request.address
      match = excusing.match(address)
      alibi = excusing.choice(address, match).alibi(answered(match))
      following = excusing.added(alibi, match)
      ["added the alibi #{following.name_of(alibi)} for #{match.address} to #{@request.alibi_file}", following]
    end

    private def answered(match)
      interview = Interview.new(@request, subject: match.to_s)
      interview.answers(@asking.answers(interview.files, input: @request.input?))
    end
  end
end
