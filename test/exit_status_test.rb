# frozen_string_literal: true

require "test_helper"

class ExitStatusTest < Minitest::Test
  def test_every_alibi_file_passing_is_passed
    assert_equal(Alibi::ExitStatus::PASSED, Alibi::ExitStatus.of([true, true], named: 2))
  end

  def test_no_alibi_file_named_is_passed
    assert_equal(Alibi::ExitStatus::PASSED, Alibi::ExitStatus.of([], named: 0))
  end

  def test_one_failure_among_passes_is_failed
    assert_equal(Alibi::ExitStatus::FAILED, Alibi::ExitStatus.of([true, false, true], named: 3))
  end

  def test_a_file_that_could_not_be_read_is_errored_even_when_every_other_passed
    assert_equal(Alibi::ExitStatus::ERRORED, Alibi::ExitStatus.of([true], named: 2))
  end

  def test_an_error_outweighs_a_failure
    assert_equal(Alibi::ExitStatus::ERRORED, Alibi::ExitStatus.of([false], named: 2))
  end

  def test_the_statuses_are_the_numbers_a_script_reads
    assert_equal(
      [0, 1, 2, 130],
      [
        Alibi::ExitStatus::PASSED,
        Alibi::ExitStatus::FAILED,
        Alibi::ExitStatus::ERRORED,
        Alibi::ExitStatus::INTERRUPTED,
      ]
    )
  end
end
