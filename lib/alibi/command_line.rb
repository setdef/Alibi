# frozen_string_literal: true

module Alibi
  class CommandLine
    def initialize(out:, err:, folder: Dir.pwd, projects: Projects.new(folder))
      @out = out
      @err = err
      @folder = folder
      @projects = projects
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
      names = request.alibi_files { AlibiFolder.new(@folder).names }
      files = AlibiFiles.new(names, folder: @folder, err: @err)
      request.list? ? list_each(files) : Checking.new(files, projects: @projects, out: @out).run
    end

    private def list_each(files)
      read = files.read
      AlibiList.new(read).write(@out)
      read.complete? ? ExitStatus::PASSED : ExitStatus::ERRORED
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
