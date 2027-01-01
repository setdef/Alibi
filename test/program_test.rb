# frozen_string_literal: true

require "stringio"
require "test_helper"

class ProgramTest < Minitest::Test
  def test_runs_a_command_line_on_the_streams_it_is_given_and_answers_the_exit_status
    out = StringIO.new
    err = StringIO.new
    program = Alibi::Program.new(out:, err:)

    assert_equal([0, 2], [program.run(["--version"]), program.run(["--bogus"])])
    assert_equal("#{Alibi::VERSION}\n", out.string)
    assert_match(/\Aalibi: Invalid flag `--bogus`/, err.string)
  end
end
