# frozen_string_literal: true

module Alibi
  class Launch
    def initialize(process: Process)
      @process = process
      freeze
    end

    def run(program, arguments)
      # The program is named twice, as [path, name], so that Ruby starts it itself and never gives a shell a string.
      _, status = @process.wait2(@process.spawn([program, program], *arguments))
      ShellStatus.new(status).code
    end
  end
end
