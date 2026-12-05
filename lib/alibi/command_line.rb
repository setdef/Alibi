# frozen_string_literal: true

module Alibi
  class CommandLine
    def initialize(out:, err:, folder: Dir.pwd, projects: Projects.new(folder), asking: Asking.new)
      @out = out
      @err = err
      @surroundings = Surroundings.new(folder:, projects:, asking:)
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
    rescue UsageError => e
      # Last, since a person looks at the end of the output first.
      fail_with(e.faults + [usage_spec.hint(arguments)])
    end

    private def answer(lines)
      return if lines.empty?

      @out.puts(lines)
      ExitStatus::PASSED
    end

    private def perform(request)
      return check_or_list(request) unless request.init?

      Initializing.new(request.init, surroundings: @surroundings, out: @out).run
    end

    private def check_or_list(request)
      files = @surroundings.alibi_files(request, err: @err)
      return Checking.new(files, projects: @surroundings, out: @out).run unless request.list?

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
