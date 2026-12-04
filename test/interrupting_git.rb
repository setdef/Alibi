# frozen_string_literal: true

# Loaded with `ruby -r` before exe/alibi, so that a test can interrupt a run while it waits for git: git is a Ruby that
# sleeps for a second, and the wait ends with an Interrupt in the main thread after 0.2 seconds, as Ctrl-C ends it.
# Another process's signal can't do that on every system: on Windows it ends the process outright.
require "alibi"
require "open3"
require "rbconfig"
require "timeout"

# Makes the call to git that Open3 runs wait, and interrupts the run while it does.
module InterruptingGit
  def capture3(*command, **)
    environment = command.first.is_a?(Hash) ? [command.first] : []
    Timeout.timeout(0.2, Interrupt) { super(*environment, RbConfig.ruby, "-e", "sleep 1", **) }
  end
end

Open3.singleton_class.prepend(InterruptingGit)
