# frozen_string_literal: true

require_relative("timed_command")

# The seconds that the check may take. It takes about five on a quiet machine, so a check past this limit has hung.
STEEP_SECONDS = 120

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
  abort("#{e.message}. Steep sometimes hangs when a worker dies, as setdef/Alibi#43 records.")
end
