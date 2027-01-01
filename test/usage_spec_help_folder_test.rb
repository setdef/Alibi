# frozen_string_literal: true

require "test_helper"

class UsageSpecHelpFolderTest < Minitest::Test
  # A command that reads the project takes the folder it runs in as the project.
  def test_the_help_of_each_command_that_reads_the_project_says_where_to_run_it
    [["", ["help"]], [" init", %w[help init]], [" add", %w[help add]], [" remove --stale", %w[help remove]]]
      .each do |command, call|
        said = "Run alibi#{command} at the top of the project: every glob and every path starts in the folder where " \
          "it runs."

        assert_includes(Alibi::UsageSpec.new.public_send(*call).split.join(" "), said)
      end
  end
end
