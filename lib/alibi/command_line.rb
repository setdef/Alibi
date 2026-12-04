# frozen_string_literal: true

module Alibi
  class CommandLine
    PASSED = 0
    FAILED = 1
    ERRORED = 2
    private_constant(:PASSED, :FAILED, :ERRORED)

    def initialize(out:, err:, folder: Dir.pwd, projects: Projects.new(folder))
      @out = out
      @err = err
      @folder = folder
      @projects = projects
    end

    def run(arguments)
      usage_spec = UsageSpec.new
      request = Request.new(usage_spec.read(arguments))
      answer(request.answers(usage_spec)) || perform(request)
    rescue UsageError, Error => e
      fail_with(e.message)
    end

    private def answer(lines)
      return if lines.empty?

      @out.puts(lines)
      PASSED
    end

    private def perform(request)
      names = request.alibi_files { AlibiFolder.new(@folder).names }
      files = AlibiFiles.new(names, folder: @folder, err: @err)
      request.list? ? list_each(files) : check_each(files)
    end

    private def check_each(files)
      statuses = files.map(ERRORED) { |name, path, file| report_on(name, path, file) }
      # The highest status wins, so an error in any alibi file outweighs a failure.
      statuses.max
    end

    private def list_each(files)
      listed = files.map(nil) do |name, _path, file|
        [name, file] #: [String, AlibiFile]
      end
      unread = AlibiList.new(listed).write(@out)
      unread.zero? ? PASSED : ERRORED
    end

    private def report_on(name, path, file)
      verdict = file.check(@projects.containing(File.dirname(path)))
      Report.new(name, verdict).write(@out)
      verdict.passed? ? PASSED : FAILED
    end

    private def fail_with(message)
      ErrorLine.new(message).write(@err)
      ERRORED
    end
  end
end
