# frozen_string_literal: true

require "alibi_ids"
require "fileutils"
require "open3"
require "rbconfig"
require "shellwords"
require "test_helper"
require "tmpdir"

# `alibi list` as the textconv driver that makes `git diff` and `git log -p` show each alibi's ID. One working tree for
# all the tests, with three commits, and a run of exe/alibi for each file a diff reads, so it is one of the few tests that
# start git and Ruby.
class GitTextconvTest < Minitest::Test
  EXECUTABLE = File.expand_path("../exe/alibi", __dir__)
  LIB = File.expand_path("../lib", __dir__)
  PATH = ".config/alibi/rubocop-disable-never.kdl"
  HEAD = <<~KDL
    files "**/*.c"
    pattern "NOLINT"
  KDL
  TOTAL = <<~KDL

    alibi "src/invoice.c" {
      snippet "total = sum(lines) // NOLINT"
      reason "`total` mirrors the tax authority's worksheet."
    }
  KDL
  TAX = <<~KDL

    alibi "src/invoice.c" {
      snippet "tax = rate(lines) // NOLINT"
      reason "The rate table is still being agreed with the auditor."
    }
  KDL
  # Git reads no configuration of the person who runs the tests, and words its output in English.
  ENVIRONMENT = [["GIT_CONFIG_GLOBAL", File::NULL], %w[GIT_CONFIG_NOSYSTEM 1], %w[LC_ALL C]].to_h.freeze
  ROOT = Dir.mktmpdir("alibi-git-textconv-")
  TOTAL_ID = AlibiIds.id("total = sum(lines) // NOLINT", path: "src/invoice.c")
  TAX_ID = AlibiIds.id("tax = rate(lines) // NOLINT", path: "src/invoice.c")
  private_constant(:TOTAL_ID, :TAX_ID, :EXECUTABLE, :LIB, :PATH, :HEAD, :TOTAL, :TAX, :ENVIRONMENT, :ROOT)

  Minitest.after_run { FileUtils.remove_entry(ROOT) }

  def self.git(*arguments)
    command = ["git", "-C", ROOT, "-c", "user.name=Test", "-c", "user.email=test@example.com", *arguments]
    output, status = Open3.capture2e(ENVIRONMENT, *command)
    raise(IOError, "#{command.join(' ')} failed: #{output}") unless status.success?

    output
  end

  def self.commit(message, alibis)
    File.write(File.join(ROOT, PATH), "#{HEAD}#{alibis}")
    git("add", "--all")
    git("commit", "--quiet", "--message", message)
  end

  FileUtils.mkdir_p(File.join(ROOT, ".config/alibi"))
  git("init", "--quiet")
  File.write(File.join(ROOT, ".gitattributes"), "*.kdl diff=alibi\n")
  # What the README tells people to run, with the paths of this checkout, since the tests don't install Alibi.
  git("config", "diff.alibi.textconv", Shellwords.join([RbConfig.ruby, "-I#{LIB}", EXECUTABLE, "list"]))
  commit("Excuse total", TOTAL)
  commit("Excuse tax", TOTAL + TAX)
  commit("Reword", (TOTAL + TAX).sub("auditor.", "auditor and the tax office."))

  def test_git_diff_shows_each_alibi_with_its_id
    added = <<~DIFF.gsub(/^\|/, "")
      |+
      |+alibi #{TAX_ID} src/invoice.c
      |+  tax = rate(lines) // NOLINT
      |+  reason:
      |+  The rate table is still being agreed with the auditor.
    DIFF

    assert_includes(diff("HEAD~2", "HEAD~1"), added)
  end

  def test_a_change_to_a_reason_shows_with_the_line_of_its_alibi_in_the_hunk
    diff = diff("HEAD~1", "HEAD")

    assert_includes(diff, "@@ -6,4 +6,4 @@ alibi #{TOTAL_ID} src/invoice.c\n alibi #{TAX_ID} src/invoice.c\n")
    assert_includes(diff, "+  The rate table is still being agreed with the auditor and the tax office.\n")
  end

  def test_git_log_shows_each_commit_with_the_alibis_it_changed
    log = self.class.git("log", "--patch", "--format=%s")

    assert_equal(["Reword", "Excuse tax", "Excuse total"], log.scan(/^(?:Reword|Excuse tax|Excuse total)$/))
    assert_includes(log, "+alibi #{TOTAL_ID} src/invoice.c\n")
  end

  def test_git_diff_of_the_working_tree_shows_the_alibis_too
    File.write(File.join(ROOT, PATH), "#{HEAD}#{TOTAL}")

    assert_includes(self.class.git("diff"), "-alibi #{TAX_ID} src/invoice.c\n")
  ensure
    self.class.git("checkout", "--", PATH)
  end

  def test_git_diff_with_function_context_and_no_textconv_shows_each_changed_alibi_whole_with_its_reason
    diff = diff("HEAD~1", "HEAD", "--no-textconv", "--function-context")

    assert_includes(diff, "@@ -8,5 +8,5 @@ alibi \"src/invoice.c\" {\n")
    assert_includes(diff, <<~DIFF.gsub(/^\|/, ""))
      |   snippet "tax = rate(lines) // NOLINT"
      |-  reason "The rate table is still being agreed with the auditor."
      |+  reason "The rate table is still being agreed with the auditor and the tax office."
      | }
    DIFF
  end

  private def diff(from, to, *options)
    self.class.git("diff", *options, from, to, "--", ".config/alibi/")
  end
end
