# frozen_string_literal: true

# Runs a command with a time limit. When the command runs past the limit, it ends the command and everything the
# command started, then raises TimedOut.
#
# The command starts in a process group of its own, because ending only the command's own process would leave the
# processes it started running, still holding the gate's output open. Each system has its own way to start a process
# group and to end one, so each has its own class: Unix and Windows.
class TimedCommand
  # Raised when a command runs past its time limit.
  class TimedOut < StandardError; end

  # How long, in seconds, to wait for a command's process to be gone once its group has been ended.
  GRACE = 5
  private_constant(:GRACE)

  # Unix starts a group with +pgroup+, which makes the command's process ID the group's, and ends it with +kill+ given
  # the negated group ID. Ruby doesn't support +pgroup+ on Windows.
  class Unix
    # The options for +spawn+ that start the group.
    def spawn_options
      { pgroup: true }
    end

    # The words of the command that ends the group that the process with ID +pid+ leads.
    def kill_command(pid)
      ["kill", "-KILL", "--", "-#{pid}"]
    end
  end

  # Windows starts a group with +new_pgroup+. Process.kill ends only the process it names there, so +taskkill+ ends the
  # process and every process it started, with +/T+.
  class Windows
    # The options for +spawn+ that start the group.
    def spawn_options
      { new_pgroup: true }
    end

    # The words of the command that ends the process with ID +pid+ and every process it started.
    def kill_command(pid)
      ["taskkill", "/T", "/F", "/PID", pid.to_s]
    end
  end

  # The system that Gem.win_platform? tells apart, as a table so that choosing one is no branch.
  SYSTEMS = { true => Windows.new, false => Unix.new }.freeze
  private_constant(:SYSTEMS)

  # A command, as the words of its program and its arguments, to end after +seconds+. +windows+ says which system's
  # way to start and end a process group to use, and is this system by default.
  def initialize(*command, seconds:, windows: Gem.win_platform?)
    @command = command
    @seconds = seconds
    @system = SYSTEMS[windows]
  end

  # Runs the command and returns its Process::Status once it ends. Raises TimedOut after ending the command and
  # everything it started, when it runs longer than the limit.
  def run
    command = @command
    pid = spawn(*command, **@system.spawn_options)
    waiter = Process.detach(pid)
    return waiter.value if waiter.join(@seconds)

    end_group(pid)
    waiter.join(GRACE)
    raise(TimedOut, "#{@command.join(' ')} ran longer than #{@seconds} seconds")
  end

  # Ends the process with ID +pid+ and everything it started, which on Unix is its whole process group. A process that
  # has already ended is no error. It returns whether the system's command to end them succeeded.
  def end_group(pid)
    system(*@system.kill_command(pid), out: File::NULL, err: File::NULL)
  end
end
