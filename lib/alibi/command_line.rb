# frozen_string_literal: true

module Alibi
  class CommandLine
    def initialize(
      out:,
      err:,
      # Not Dir.pwd, which on Windows gives a symlink that leads to the folder, and a walk of the project follows none.
      folder: File.realpath("."),
      project: Project.new(folder),
      asking: Asking.new(folder:)
    )
      @out = out
      @err = err
      @locating = Locating.new(folder:, project:)
      @asking = asking
    end

    def run(arguments)
      understand(UsageSpec.new, arguments)
    rescue Error => e
      fail_with(e.faults)
    rescue Interrupt
      interrupted
    end

    private def understand(usage_spec, arguments)
      request = Request.new(usage_spec.read(arguments))
      answer(request.answers(usage_spec)) || perform(request)
    rescue UsageError, BareCommand => e
      e.explain_to(@err, usage_spec, arguments)
      ExitStatus::ERRORED
    end

    private def answer(lines)
      return if lines.empty?

      @out.puts(lines)
      ExitStatus::PASSED
    end

    private def perform(request)
      writing = request.writing(@locating, @asking, @out)
      writing ? writing.run : check_or_list(request)
    end

    private def check_or_list(request)
      files = @locating.alibi_files(request, err: @err)
      return Checking.new(files, project: @locating, out: @out).run unless request.list?

      Listing.new(files, ids: request.ids, out: @out, err: @err).run
    end

    private def interrupted
      ErrorLine.new("interrupted").write(@err)
      ExitStatus::INTERRUPTED
    end

    private def fail_with(faults)
      ErrorLines.new(faults).write(@err)
      ExitStatus::ERRORED
    end
  end
end
