# frozen_string_literal: true

# Loaded with `ruby -r` before exe/alibi, so that a test can interrupt a real run: when the check asks for the project of
# an alibi file, the process sends itself the interrupt that Ctrl-C sends, and waits for it. Ruby on each system turns
# it into an Interrupt as it does a Ctrl-C. Another process can't send it the same way on every system: on Windows,
# Process.kill(:INT, pid) ends the process outright, and a real Ctrl-C reaches every process of the console that shares
# a process group.
require "alibi"

# Makes Alibi::Projects interrupt the run that asks it for a project.
module InterruptingProjects
  # The environment variable ALIBI_PROJECTS_BEFORE_INTERRUPT says how many projects to give before the interrupt.
  GIVEN = Queue.new
  private_constant(:GIVEN)

  def containing(folder)
    GIVEN << folder
    return super if GIVEN.size <= Integer(ENV.fetch("ALIBI_PROJECTS_BEFORE_INTERRUPT", "0"))

    Process.kill(:INT, Process.pid)
    sleep
  end
end

Alibi::Projects.prepend(InterruptingProjects)
