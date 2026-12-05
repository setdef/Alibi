# frozen_string_literal: true

module Alibi
  class Amending
    def initialize(request, locating:, asking:, out:)
      @request = request
      @locating = locating
      @asking = asking
      @out = out
      freeze
    end

    def run
      file = @locating.existing_file(@request.alibi_file)
      amendment = amendment_in(file.alibi_file)
      file.write(Formats.one.write(amendment.alibi_file))
      tell(amendment)
    end

    private def amendment_in(alibi_file)
      id = IdSelection.new(alibi_file, [@request.id]).one(@request.alibi_file)
      amendment = Amendment.for(alibi_file, id)
      amendment.with(answered(amendment))
    end

    private def answered(amendment)
      reinterview = Reinterview.new(@request, amendment.answers, subject: amendment.subject)
      reinterview.answers(@asking.answers(reinterview.files, input: @request.input?))
    end

    private def tell(amendment)
      name = @request.alibi_file
      said = "amended #{amendment.said} in #{name}, changing #{amendment.changed}"
      @out.puts(Escaped.new("#{said}; to check it, run alibi #{FileWord.new(name)}"))
      ExitStatus::PASSED
    end
  end
end
