# frozen_string_literal: true

require "init_fixtures"

# What `alibi init` does with nothing after it, and with a flag but no alibi file: the first gets the help page of
# `init` and no fault, the second gets its faults and the hint.
class CommandLineInitBareTest < Minitest::Test
  include InitFixtures

  def test_a_bare_init_prints_the_help_page_of_init_on_standard_error_with_no_fault_and_no_hint
    assert_equal(2, run_with("init"))
    assert_equal(help_page_of_init, @err.string)
    assert_includes(@err.string, "Usage: alibi init")
  end

  def test_a_bare_init_writes_nothing_on_standard_output_and_no_file
    run_with("init")

    assert_empty(@out.string)
    assert_empty(Dir.children(@folder))
  end

  def test_an_init_with_nothing_but_the_separator_is_a_bare_init_too
    assert_equal(2, run_with("init", "--"))
    assert_equal(help_page_of_init, @err.string)
  end

  def test_an_init_with_a_flag_and_no_alibi_file_keeps_its_faults_and_its_hint_and_no_help_page
    assert_equal(2, run_with("init", "--no-input"))
    lines = @err.string.lines

    assert_equal([4, "alibi: run alibi init --help to see how to use alibi init\n"], [lines.size, lines.last])
    refute_includes(@err.string, "Usage:")
  end

  # What `alibi init --help` prints, which is what a bare init prints too.
  private def help_page_of_init
    page = StringIO.new
    Alibi::CommandLine.new(out: page, err: StringIO.new, folder: @folder).run(["init", "--help"])
    page.string
  end
end
