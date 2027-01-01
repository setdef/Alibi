# frozen_string_literal: true

# Loaded with `ruby -r` before exe/alibi, so that a test can interrupt a real run: when a check asks for the project's
# files, the process sends itself the interrupt that Ctrl-C sends, and waits for it. Ruby on each system turns it into
# an Interrupt as it does a Ctrl-C. Another process can't send it the same way on every system: on Windows,
# Process.kill(:INT, pid) ends the process outright, and a real Ctrl-C reaches every process of the console that shares
# a process group.
require "alibi"

# Makes Alibi::Project interrupt the run that asks it for its files.
module InterruptingProject
  # The environment variable ALIBI_CHECKS_BEFORE_INTERRUPT says how many checks to let through before the interrupt.
  GIVEN = Queue.new
  private_constant(:GIVEN)

  def paths(glob)
    GIVEN << glob
    return super if GIVEN.size <= Integer(ENV.fetch("ALIBI_CHECKS_BEFORE_INTERRUPT", "0"))

    Process.kill(:INT, Process.pid)
    sleep
  end
end

Alibi::Project.prepend(InterruptingProject)
