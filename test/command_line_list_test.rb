# frozen_string_literal: true

require "alibi_ids"
require "fileutils"
require "memory_project"
require "sealed_text"
require "stringio"
require "test_helper"
require "tmpdir"

module Alibi
  class CommandLineListTest < Minitest::Test
    include(SealedText)

    class NoProject
      def paths(_glob)
        raise(ArgumentError, "listing asked for the project's files")
      end
    end

    TOTAL_SHORT = <<~KDL
      files "src/**/*.c"
      pattern "NOLINT"

      alibi "src/invoice.c" {
        snippet "total = sum(lines) // NOLINT"
        reason "`total` mirrors the tax authority's worksheet."
      }
    KDL
    TOTAL = SealedText.of(TOTAL_SHORT)
    TOTAL_LINES = <<~OUT.freeze
      alibi #{AlibiIds.id('total = sum(lines) // NOLINT', path: 'src/invoice.c')} src/invoice.c
        total = sum(lines) // NOLINT
        reason:
        `total` mirrors the tax authority's worksheet.
    OUT
    NONE = "alibi: no alibi files in .config/alibi/: name one on the command line, run Alibi at the top of the " \
      "project if this folder isn't it, or write one with alibi init\n"
    OTHER = SealedText.of(%(files "**/*.c"\npattern "x"\nalibi "b.rb" {\n  snippet "x"\n  reason "Why."\n}\n))
    private_constant(:NoProject, :TOTAL_SHORT, :TOTAL, :TOTAL_LINES, :NONE, :OTHER)

    def setup
      @out = StringIO.new
      @err = StringIO.new
      @folder = Dir.mktmpdir("alibi-command-line-list-")
    end

    def teardown
      FileUtils.remove_entry(@folder)
    end

    def test_lists_each_alibi_of_one_alibi_file_with_no_line_for_its_name
      write(["a.kdl", TOTAL])

      assert_equal(0, run_with("list", "a.kdl"))
      assert_equal(TOTAL_LINES, without_answers(@out.string))
      assert_empty(@err.string)
    end

    def test_lists_every_alibi_file_of_the_alibi_folder_by_name_each_under_its_name_when_there_are_several
      write([".config/alibi/b.kdl", OTHER], [".config/alibi/a.kdl", TOTAL])

      assert_equal(0, run_with("list"))
      assert_equal(<<~OUT, without_answers(@out.string))
        .config/alibi/a.kdl
        #{TOTAL_LINES}
        .config/alibi/b.kdl
        alibi #{AlibiIds.id('x', path: 'b.rb')} b.rb
          x
          reason:
          Why.
      OUT
    end

    def test_the_alibi_file_of_the_alibi_folder_alone_has_no_line_for_its_name
      write([".config/alibi/a.kdl", TOTAL])

      assert_equal(0, run_with("list"))
      assert_equal(TOTAL_LINES, without_answers(@out.string))
    end

    def test_an_alibi_file_with_a_glob_that_matches_nothing_is_listed_since_listing_reads_no_project
      write(["a.kdl", sealed(TOTAL_SHORT.sub("src/**/*.c", "nowhere/**"))])

      assert_equal(0, run_with("list", "a.kdl"))
      assert_equal(TOTAL_LINES, without_answers(@out.string))
    end

    def test_an_alibi_file_that_cannot_be_read_is_an_error_that_names_it
      assert_equal(2, run_with("list", "missing.kdl"))
      assert_equal("alibi: missing.kdl: can't read the alibi file: no such file or directory\n", @err.string)
      assert_empty(without_answers(@out.string))
    end

    def test_the_other_alibi_files_are_still_listed_after_an_error
      write(["a.kdl", TOTAL], ["c.kdl", OTHER])

      assert_equal(2, run_with("list", "a.kdl", "missing.kdl", "c.kdl"))
      assert_includes(without_answers(@out.string), "a.kdl\n#{TOTAL_LINES}")
      assert_includes(without_answers(@out.string), "c.kdl\nalibi")
    end

    def test_an_alibi_file_that_is_not_valid_is_an_error_that_names_it
      write(["bad.kdl", sealed_nodes(%(files "src/**/*.c"\n))])

      assert_equal(2, run_with("list", "bad.kdl"))
      assert_equal("alibi: bad.kdl: no `pattern` node: add one, with a regexp\n", @err.string)
      assert_empty(without_answers(@out.string))
    end

    def test_with_no_alibi_file_and_no_alibi_folder_is_an_error
      assert_equal(2, run_with("list"))
      assert_equal(NONE, @err.string)
    end

    def test_an_option_beside_list_is_an_error_with_nothing_listed
      write(["a.kdl", TOTAL])

      assert_equal(2, run_with("list", "--version", "a.kdl"))
      assert_includes(@err.string, "alibi: Invalid flag `--version`: no such flag\n")
      assert_empty(without_answers(@out.string))
    end

    def test_an_alibi_file_named_list_after_a_double_dash_is_checked_and_not_listed
      write(["list", TOTAL])
      project = MemoryProject.new(["src/a.c", "x = 1\n"])

      command_line = CommandLine.new(out: @out, err: @err, folder: @folder, project:)

      assert_equal(1, command_line.run(["--", "list"]))
      assert_match(/\Alist: failed: 1 alibi in 1 file/, without_answers(@out.string))
    end

    private def write(*files)
      files.each do |path, text|
        FileUtils.mkdir_p(File.dirname(File.join(@folder, path)))
        File.write(File.join(@folder, path), text)
      end
    end

    private def run_with(*arguments)
      CommandLine.new(out: @out, err: @err, folder: @folder, project: NoProject.new).run(arguments)
    end
  end
end
