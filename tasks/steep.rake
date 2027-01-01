# frozen_string_literal: true

require_relative("timed_command")

# Well past the slowest check that ended by itself: 131 seconds, on a busy Windows system (setdef/Alibi#66).
STEEP_SECONDS = 600

STEEP_HISTORY = "Steep has hung when a worker died (setdef/Alibi#43), and has taken 131 seconds on a busy system " \
  "(setdef/Alibi#66)."

# With more than one worker, Steep 2.1.0 hangs when a worker dies (setdef/Alibi#43).
STEEP_COMMAND = %w[bundle exec steep check --jobs=1].freeze

desc "Type-check lib, exe, and the tasks with Steep"
task :steep do
  status = TimedCommand.new(*STEEP_COMMAND, seconds: STEEP_SECONDS).run
  abort("steep check failed (#{status.exitstatus})") unless status.success?
rescue TimedCommand::TimedOut => e
  abort("#{e.message}. #{STEEP_HISTORY}")
end
