# frozen_string_literal: true

module Alibi
  class Adding
    def initialize(request, locating:, asking:, out:)
      @request = request
      @locating = locating
      @asking = asking
      @out = out
      freeze
    end

    def run
      # The match, and everything a check would refuse, comes before the first question, so that no one answers for
      # an alibi that can't be written.
      said, = AddingMatch.new(@request, asking: @asking).add(@locating.excusing(@request.alibi_file))
      tell(said)
    end

    private def tell(said)
      @out.puts(Escaped.new("#{said}; to check it, run alibi #{FileWord.new(@request.alibi_file)}"))
      ExitStatus::PASSED
    end
  end
end
