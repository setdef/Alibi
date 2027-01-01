# frozen_string_literal: true

require "alibi_ids"
require "fileutils"
require "memory_project"
require "sealed_text"
require "stringio"
require "test_helper"
require "tmpdir"

module Alibi
  class CommandLineAlibiFailuresTest < Minitest::Test
    STALE_ALIBI = SealedText.of(<<~KDL)
      files "lib/**/*.rb"
      pattern "TODO"

      alibi "lib/a.rb" {
        snippet "gone # TODO"
        reason "Waits on #12."
      }
    KDL
    private_constant(:STALE_ALIBI)

    def setup
      @out = StringIO.new
      @folder = Dir.mktmpdir("alibi-command-line-alibi-failures-")
    end

    def teardown
      FileUtils.remove_entry(@folder)
    end

    def test_a_line_about_an_alibi_ends_with_the_command_that_lists_it_with_the_name_of_the_alibi_file_as_given
      File.write(File.join(@folder, "todos.kdl"), STALE_ALIBI)
      id = AlibiIds.id("gone # TODO", path: "lib/a.rb")

      assert_equal(1, run_with("todos.kdl"))
      assert_equal(
        "todos.kdl: failed: 1 alibi in 1 file\nlib/a.rb: #{AlibiIds.called('gone # TODO', path: 'lib/a.rb')} " \
          "matches nothing: run alibi remove todos.kdl #{id}, and, if its match is still there, " \
          "alibi add todos.kdl PATH:LINE for it; to see it, run alibi list todos.kdl --id #{id}\n",
        @out.string
      )
    end

    def test_the_command_lists_from_the_alibi_file_in_the_folder_of_alibi_files_when_the_check_found_it_there
      FileUtils.mkdir_p(File.join(@folder, ".config/alibi"))
      File.write(File.join(@folder, ".config/alibi/todos.kdl"), STALE_ALIBI)

      assert_equal(1, run_with)
      assert_includes(@out.string, "run alibi list .config/alibi/todos.kdl --id ")
    end

    private def run_with(*arguments)
      projects = MemoryProject.new(["lib/a.rb", "done\n"])
      CommandLine.new(out: @out, err: StringIO.new, folder: @folder, project: projects).run(arguments)
    end
  end
end
