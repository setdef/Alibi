# frozen_string_literal: true

module Alibi
  class Launch
    def initialize(process: Process)
      @process = process
      freeze
    end

    def run(program, arguments)
      # Given a command as [path, name], Ruby never starts a shell.
      _, status = @process.wait2(@process.spawn([program, program], *arguments))
      ShellStatus.new(status).code
    end
  end
end
