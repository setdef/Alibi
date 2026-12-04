# frozen_string_literal: true

require_relative("timed_command")

# The seconds that the check may take. One worker's check took 2 seconds on Linux (8 runs) and 6 to 16 on Windows (51
# runs), except one Windows run that took 131 seconds and exited 0, while the system was busy (setdef/Alibi#66). A busy
# system slowed the check 20 times, and the check ended on its own, so the limit has to clear the slowest run seen with
# room to spare: 600 seconds is more than four times that. A check past it has hung.
STEEP_SECONDS = 600

# What a check past the limit has been before, for the message that ends it.
STEEP_HISTORY = "Steep has hung when a worker died (setdef/Alibi#43), and has taken 131 seconds on a busy system " \
  "(setdef/Alibi#66)."

# Steep 2.1.0 starts a primary worker only when it runs two or more workers, and only that worker traps SIGCHLD with a
# Process.wait that raises Errno::ECHILD when no child is left to wait for. The worker then dies, the master's next write
# to it raises Errno::EPIPE, and the master never exits (setdef/Alibi#43). One worker is no primary, so it has no trap.
# This project is small enough that one worker finishes sooner than several do.
STEEP_COMMAND = %w[bundle exec steep check --jobs=1].freeze

desc "Type-check lib, exe, and the tasks with Steep"
task :steep do
  status = TimedCommand.new(*STEEP_COMMAND, seconds: STEEP_SECONDS).run
  abort("steep check failed (#{status.exitstatus})") unless status.success?
rescue TimedCommand::TimedOut => e
  abort("#{e.message}. #{STEEP_HISTORY}")
end
