# frozen_string_literal: true

module Alibi
  class Adding
    def initialize(request, surroundings:, out:)
      @request = request
      @surroundings = surroundings
      @out = out
      freeze
    end

    def run
      name = @request.alibi_file
      file = @surroundings.existing_file(name)
      # The match, and everything a check would refuse, comes before the first question, so that no one answers for
      # an alibi that can't be written.
      added, said = added_to(Excusing.new(file.alibi_file, @surroundings.project_of(name), name))
      file.write(Formats.one.write(added))
      tell(said)
    end

    private def added_to(excusing)
      address = @request.address
      match = excusing.match(address)
      alibi = excusing.choice(address, match).alibi(answered)
      added = excusing.added(alibi, match)
      [added, "added the alibi #{added.name_of(alibi)} for #{match.address} to #{@request.alibi_file}"]
    end

    private def answered
      interview = Interview.new(@request)
      interview.answers(@surroundings.answers(interview.files, input: @request.input?))
    end

    private def tell(said)
      @out.puts(Escaped.new("#{said}; to check it, run alibi #{FileWord.new(@request.alibi_file)}"))
      ExitStatus::PASSED
    end
  end
end
