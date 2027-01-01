# frozen_string_literal: true

require "fileutils"
require "open3"
require "rbconfig"
require "scratch_folder"
require "sealed_text"
require "test_helper"
require "tmpdir"

# One run of exe/alibi for each exit status, in a git working tree of its own.
class ExecutableTest < Minitest::Test
  EXECUTABLE = File.expand_path("../exe/alibi", __dir__)
  LIB = File.expand_path("../lib", __dir__)
  REMEDY = ": fix the code, or run alibi add todos.kdl PATH:LINE for each match with no alibi"
  INTERRUPTING = File.expand_path("interrupting_project.rb", __dir__)
  # How a run that Ctrl-C interrupts ends, as [signal, exit status]: by SIGINT where the system has the signal, and with
  # status 130 on Windows, which has none.
  INTERRUPTED_ENDING = (Gem.win_platform? ? [nil, 130] : [Signal.list["INT"], nil]).freeze
  private_constant(:EXECUTABLE, :LIB, :REMEDY, :INTERRUPTING, :INTERRUPTED_ENDING)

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

  def test_checks_the_files_on_disk_that_git_ignores_with_no_git_on_the_path
    write(".gitignore", "/lib/generated.rb\n")
    write("lib/generated.rb", "# TODO\n")
    out = "todos.kdl: failed: 2 matches in 2 files#{REMEDY}\nlib/app.rb:1: x = 1 # TODO\nlib/generated.rb:1: # TODO\n"

    Dir.mktmpdir("alibi-executable-no-git-") do |no_git|
      env = { PATH: no_git }.transform_keys(&:to_s)

      assert_equal([out, "", 1], alibi("todos.kdl", env:))
    end
  end

  # Alibi runs in the folder that a symlink leads to, so the absolute path has another name for that folder.
  def test_an_alibi_file_outside_the_folder_it_runs_in_is_an_error_and_one_reached_through_a_symlink_is_not
    linked = link_to_a_project
    name = File.join(linked, "todos.kdl")

    out, err, status = alibi("../todos.kdl", name, chdir: linked)

    assert_equal(["#{name}: passed: no matches in 1 file\n", 2], [out, status])
    assert_match(%r{\Aalibi: \.\./todos\.kdl: is outside the folder where Alibi runs, [^\n]+\n\z}, err)
  end

  def test_checks_a_project_that_a_symlink_leads_to
    assert_equal(["todos.kdl: passed: no matches in 1 file\n", "", 0], alibi("todos.kdl", chdir: link_to_a_project))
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

  def test_writes_the_verdicts_it_has_reached_before_it_ends_by_sigint
    write("fixmes.kdl", SealedText.of(%(files "lib/**/*.rb"\npattern "FIXME"\n)))
    env = { ALIBI_CHECKS_BEFORE_INTERRUPT: "1" }.transform_keys(&:to_s)

    out, err, status = run_alibi("fixmes.kdl", "todos.kdl", env:, before: ["-r#{INTERRUPTING}"])

    assert_equal(
      ["fixmes.kdl: passed: no matches in 1 file\n", "alibi: interrupted\n", INTERRUPTED_ENDING],
      [out, err, ending(status)]
    )
  end

  def test_prints_the_help_from_the_usage_spec_that_comes_with_it_whatever_the_folder_it_runs_in
    assert_equal([Alibi::UsageSpec.new.help, "", 0], alibi("--help", chdir: Dir.tmpdir))
  end

  private def write(path, text)
    FileUtils.mkdir_p(File.dirname(File.join(@root, path)))
    File.binwrite(File.join(@root, path), text)
  end

  # A symlink to a folder that holds a file with no match, and an alibi file for it.
  private def link_to_a_project
    write("sub/lib/here.rb", "done\n")
    write("sub/todos.kdl", SealedText.of(%(files "lib/**/*.rb"\npattern "TODO"\n)))
    File.join(@root, "linked").tap { |linked| File.symlink(File.join(@root, "sub"), linked) }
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
