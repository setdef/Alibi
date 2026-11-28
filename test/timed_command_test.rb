# frozen_string_literal: true

require_relative("test_helper")

# SimpleCov starts in test_helper, so it must load before the code it measures.
require_relative("../tasks/timed_command")

require "tmpdir"

# Checks that a command runs to its end under its limit, and that one past its limit is ended with everything it started.
class TimedCommandTest < Minitest::Test
  def test_a_command_that_ends_in_time_returns_its_status
    status = TimedCommand.new(*ruby("exit 3"), seconds: 60).run

    assert_equal(3, status.exitstatus)
  end

  def test_a_command_that_runs_past_its_limit_raises_timed_out
    error = assert_raises(TimedCommand::TimedOut) { TimedCommand.new(*ruby("sleep"), seconds: 0.2).run }

    assert_match(/ran longer than 0\.2 seconds/, error.message)
  end

  def test_unix_starts_a_group_and_ends_it_with_kill
    unix = TimedCommand::Unix.new

    assert_equal({ pgroup: true }, unix.spawn_options)
    assert_equal(["kill", "-KILL", "--", "-42"], unix.kill_command(42))
  end

  def test_windows_starts_a_group_and_ends_its_tree_with_taskkill
    windows = TimedCommand::Windows.new

    assert_equal({ new_pgroup: true }, windows.spawn_options)
    assert_equal(%w[taskkill /T /F /PID 42], windows.kill_command(42))
  end

  def test_ending_a_group_ends_a_process_that_the_command_started
    Dir.mktmpdir do |dir|
      beat = File.join(dir, "beat")
      pid = Process.spawn(*ruby(parent_script(beat)), **own_system.spawn_options)
      waiter = Process.detach(pid)
      wait_for { File.size?(beat) }

      ender.end_group(pid)
      waiter.join

      assert_silent_for_a_while(beat)
    end
  end

  def test_ending_a_group_that_has_ended_is_no_error
    pid = Process.spawn(*ruby("exit 0"), **own_system.spawn_options)
    Process.wait(pid)

    refute(ender.end_group(pid))
  end

  # A command that runs the Ruby that runs the tests, with the given script.
  private def ruby(script)
    [RbConfig.ruby, "-e", script]
  end

  # A command that ends process groups the way this system does.
  private def ender
    TimedCommand.new("unused", seconds: 1)
  end

  # The way this system starts a process group.
  private def own_system
    Gem.win_platform? ? TimedCommand::Windows.new : TimedCommand::Unix.new
  end

  # A script that starts a process which writes to +beat+ ten times a second, and then runs until it is ended.
  private def parent_script(beat)
    child = "loop { File.write(#{beat.inspect}, '.', mode: 'a'); sleep 0.1 }"
    "Process.spawn(#{RbConfig.ruby.inspect}, '-e', #{child.inspect}); sleep"
  end

  private def wait_for(seconds: 30)
    deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
    sleep(0.05) until yield || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
  end

  # Asserts that +beat+ is not empty and stops growing, which it does once nothing writes to it.
  private def assert_silent_for_a_while(beat)
    sleep(0.15)
    size = File.size(beat)
    sleep(0.35)

    assert_predicate(size, :positive?)
    assert_equal(size, File.size(beat))
  end
end
