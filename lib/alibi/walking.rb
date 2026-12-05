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
      checked = @locating.checked_alibi_file(@request.alibi_file)
      matches = checked.unexcused
      return nothing_to_add if matches.none?

      refuse(matches)
      finish(go_through(matches, checked))
    end

    private def refuse(matches)
      cause = @asking.unavailable(input: @request.input?)
      raise(matches.refusal(@request.alibi_file, cause)) if cause
    end

    private def go_through(matches, checked)
      Walk.new(@request.alibi_file, checked).through(matches) { |match, left, walk| step(match, left, walk) }
    end

    private def step(match, left, walk)
      adding = AddingMatch.new(@request.at(match.address), asking: @asking)
      WalkStep.new(match, left, adding, out: @out).take(walk)
    end

    private def finish(walk)
      @out.puts(Escaped.new(walk.to_s))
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
