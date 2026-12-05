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
      checked = @locating.checked_alibi_file(@request.alibi_file)
      addition = AddingMatch.new(@request, asking: @asking).addition(checked)
      checked.write(addition)
      tell(addition)
    end

    private def tell(addition)
      @out.puts(Escaped.new("added #{addition.said}; to check it, run alibi #{FileWord.new(@request.alibi_file)}"))
      ExitStatus::PASSED
    end
  end
end
