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
      tell(add)
    end

    def add
      name = @request.alibi_file
      file = @locating.existing_file(name)
      # The match, and everything a check would refuse, comes before the first question, so that no one answers for
      # an alibi that can't be written.
      added, said = added_to(Excusing.new(file.alibi_file, @locating.project_of(name), name))
      file.write(Formats.one.write(added))
      said
    end

    private def added_to(excusing)
      address = @request.address
      match = excusing.match(address)
      alibi = excusing.choice(address, match).alibi(answered(match))
      added = excusing.added(alibi, match)
      [added, "added the alibi #{added.name_of(alibi)} for #{match.address} to #{@request.alibi_file}"]
    end

    private def answered(match)
      interview = Interview.new(@request, subject: match.to_s)
      interview.answers(@asking.answers(interview.files, input: @request.input?))
    end

    private def tell(said)
      @out.puts(Escaped.new("#{said}; to check it, run alibi #{FileWord.new(@request.alibi_file)}"))
      ExitStatus::PASSED
    end
  end
end
