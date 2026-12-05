# frozen_string_literal: true

module Alibi
  class Walking
    def initialize(request, locating:, asking:, out:)
      @request = request
      @locating = locating
      @asking = asking
      @out = out
      freeze
    end

    def run
      matches = unexcused
      return nothing_to_add if matches.none?

      refuse(matches)
      finish(go_through(matches))
    end

    private def unexcused
      name = @request.alibi_file
      file = @locating.existing_file(name)
      Excusing.new(file.alibi_file, @locating.project_of(name), name).unexcused
    end

    private def refuse(matches)
      cause = @asking.unavailable(input: @request.input?)
      raise(matches.refusal(@request.alibi_file, cause)) if cause
    end

    private def go_through(matches)
      WalkSummary.new(@request.alibi_file).through(matches) { |match, left| step(match, left) }
    end

    private def step(match, left)
      adding = Adding.new(@request.at(match.address), locating: @locating, asking: @asking, out: @out)
      WalkStep.new(match, left, adding, out: @out).take
    end

    private def finish(summary)
      @out.puts(Escaped.new(summary.to_s))
      ExitStatus::PASSED
    end

    private def nothing_to_add
      name = FileWord.new(@request.alibi_file)
      @out.puts(
        Escaped.new("no match is without an alibi in #{name}, so nothing was written; to check it, run alibi #{name}")
      )
      ExitStatus::PASSED
    end
  end
end
