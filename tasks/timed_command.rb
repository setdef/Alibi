# frozen_string_literal: true

# Runs a command with a time limit, and ends everything it started once the limit passes.
class TimedCommand
  # The command ran past its limit.
  class TimedOut < StandardError; end

  # Seconds.
  GRACE = 5
  private_constant(:GRACE)

  # Ends a command by its process group.
  class Unix
    # Options for +spawn+.
    def spawn_options
      { pgroup: true }
    end

    # The command that ends the group of +pid+.
    def kill_command(pid)
      ["kill", "-KILL", "--", "-#{pid}"]
    end
  end

  # Ends a command by its process tree, since Process.kill on Windows ends one process.
  class Windows
    # Options for +spawn+.
    def spawn_options
      { new_pgroup: true }
    end

    # The command that ends the tree of +pid+.
    def kill_command(pid)
      ["taskkill", "/T", "/F", "/PID", pid.to_s]
    end
  end

  SYSTEMS = { true => Windows.new, false => Unix.new }.freeze
  private_constant(:SYSTEMS)

  # The command, as its program and arguments.
  def initialize(*command, seconds:, windows: Gem.win_platform?)
    @command = command
    @seconds = seconds
    @system = SYSTEMS[windows]
  end

  # The Process::Status. Raises TimedOut past the limit.
  def run
    command = @command
    pid = spawn(*command, **@system.spawn_options)
    waiter = Process.detach(pid)
    return waiter.value if waiter.join(@seconds)

    end_group(pid)
    waiter.join(GRACE)
    raise(TimedOut, "#{@command.join(' ')} ran longer than #{@seconds} seconds")
  end

  # Ends the process +pid+ and everything it started. False when that fails, as when it has ended already.
  def end_group(pid)
    system(*@system.kill_command(pid), out: File::NULL, err: File::NULL)
  end
end
