# frozen_string_literal: true

require "fileutils"
require "open3"
require "outside_git"
require "rbconfig"
require "sealed_text"
require "test_helper"
require "tmpdir"

# One run of exe/alibi for each exit status, in a git working tree of its own, and one outside any.
class ExecutableTest < Minitest::Test
  EXECUTABLE = File.expand_path("../exe/alibi", __dir__)
  LIB = File.expand_path("../lib", __dir__)
  REMEDY = ": fix the code, or run alibi add todos.kdl PATH:LINE for each match with no alibi"
  INTERRUPTING = File.expand_path("interrupting_projects.rb", __dir__)
  INTERRUPTING_GIT = File.expand_path("interrupting_git.rb", __dir__)
  # How a run that Ctrl-C interrupts ends, as [signal, exit status]: by SIGINT where the system has the signal, and with
  # status 130 on Windows, which has none.
  INTERRUPTED_ENDING = (Gem.win_platform? ? [nil, 130] : [Signal.list["INT"], nil]).freeze
  private_constant(:EXECUTABLE, :LIB, :REMEDY, :INTERRUPTING, :INTERRUPTING_GIT, :INTERRUPTED_ENDING)

  NOT_GIT = OutsideGit.folder("alibi-executable-not-git-")
  private_constant(:NOT_GIT)

  OutsideGit.write(
    NOT_GIT,
    [
      ["lib/app.rb", "x = 1 # TODO\n"],
      ["build/out.rb", "# TODO\n"],
      ["todos.kdl", SealedText.of(%(files "lib/**/*.rb"\npattern "TODO"\n))],
    ]
  )

  def setup
    @root = Dir.mktmpdir("alibi-executable-")
    system("git", "-C", @root, "init", "--quiet", exception: true)
    write("lib/app.rb", "x = 1 # TODO\r\n")
    write("todos.kdl", SealedText.of(%(files "lib/**/*.rb"\npattern "TODO"\n)))
  end

  def teardown
    FileUtils.remove_entry(@root)
  end

  def test_exits_0_when_every_match_has_its_alibi
    alibi_node = %(alibi "lib/app.rb" {\n  snippet "x = 1 # TODO"\n  reason "Why."\n}\n)
    write("todos.kdl", SealedText.of(%(files "lib/**/*.rb"\npattern "TODO"\n#{alibi_node})))

    assert_equal(["todos.kdl: passed: 1 match in 1 file, each with its alibi\n", "", 0], alibi("todos.kdl"))
  end

  def test_exits_0_when_every_alibi_file_passes
    write("fixmes.kdl", SealedText.of(%(files "lib/**/*.rb"\npattern "FIXME"\n)))

    assert_equal(["fixmes.kdl: passed: no matches in 1 file\n", "", 0], alibi("fixmes.kdl"))
  end

  def test_exits_1_when_an_alibi_file_fails
    out = "todos.kdl: failed: 1 match in 1 file#{REMEDY}\nlib/app.rb:1: x = 1 # TODO\n"

    assert_equal([out, "", 1], alibi("todos.kdl"))
  end

  def test_checks_the_files_under_a_folder_that_is_no_working_tree
    assert_equal(
      ["todos.kdl: failed: 1 match in 1 file#{REMEDY}\nlib/app.rb:1: x = 1 # TODO\n", "", 1],
      alibi("todos.kdl", chdir: NOT_GIT)
    )
  end

  def test_exits_2_with_one_line_when_git_is_not_on_the_path
    message = "git isn't on the PATH, and Alibi needs it to tell whether a folder is in a git working tree: " \
      "install git, or add the folder that holds it to the PATH"

    Dir.mktmpdir("alibi-executable-no-git-") do |no_git|
      env = { PATH: no_git }.transform_keys(&:to_s)

      assert_equal(["", "alibi: todos.kdl: #{message}\n", 2], alibi("todos.kdl", env:))
    end
  end

  def test_exits_2_on_an_error
    assert_equal(
      ["", "alibi: Invalid flag `--bogus`: no such flag\nalibi: run alibi --help to see how to use Alibi\n", 2],
      alibi("--bogus")
    )
  end

  def test_ends_by_sigint_with_one_line_and_no_backtrace_when_interrupted
    out, err, status = run_alibi("todos.kdl", before: ["-r#{INTERRUPTING}"])

    assert_equal(["", "alibi: interrupted\n", INTERRUPTED_ENDING], [out, err, ending(status)])
  end

  def test_ends_by_sigint_with_one_line_and_no_thread_report_when_interrupted_while_git_runs
    out, err, status = run_alibi("todos.kdl", before: ["-r#{INTERRUPTING_GIT}"])

    assert_equal(["", "alibi: interrupted\n", INTERRUPTED_ENDING], [out, err, ending(status)])
  end

  def test_writes_the_verdicts_it_has_reached_before_it_ends_by_sigint
    write("fixmes.kdl", SealedText.of(%(files "lib/**/*.rb"\npattern "FIXME"\n)))
    env = { ALIBI_PROJECTS_BEFORE_INTERRUPT: "1" }.transform_keys(&:to_s)

    out, err, status = run_alibi("fixmes.kdl", "todos.kdl", env:, before: ["-r#{INTERRUPTING}"])

    assert_equal(
      ["fixmes.kdl: passed: no matches in 1 file\n", "alibi: interrupted\n", INTERRUPTED_ENDING],
      [out, err, ending(status)]
    )
  end

  def test_prints_the_help_from_the_usage_spec_that_comes_with_it_whatever_the_folder_it_runs_in
    assert_equal([Alibi::UsageSpec.new.help, "", 0], alibi("--help", chdir: NOT_GIT))
  end

  private def write(path, text)
    FileUtils.mkdir_p(File.dirname(File.join(@root, path)))
    File.binwrite(File.join(@root, path), text)
  end

  private def alibi(*, **)
    out, err, status = run_alibi(*, **)
    [out, err, status.exitstatus]
  end

  private def run_alibi(*, chdir: @root, env: {}, before: [])
    Open3.capture3(env, RbConfig.ruby, "-I#{LIB}", *before, EXECUTABLE, *, chdir:)
  end

  private def ending(status)
    [status.termsig, status.exitstatus]
  end
end
