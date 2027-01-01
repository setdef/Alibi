# frozen_string_literal: true

require "alibi"

module Alibi
  module InterruptingProject
    GIVEN = Queue.new
    private_constant(:GIVEN)

    def paths(glob)
      GIVEN << glob
      return super if GIVEN.size <= Integer(ENV.fetch("ALIBI_CHECKS_BEFORE_INTERRUPT", "0"))

      # Another process can't send this: on Windows, its signal would end the run outright, and a real Ctrl-C would
      # reach every process of the console that shares a process group.
      Process.kill(:INT, Process.pid)
      sleep
    end
  end

  Project.prepend(InterruptingProject)
end
