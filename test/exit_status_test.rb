# frozen_string_literal: true

require "test_helper"

module Alibi
  class ExitStatusTest < Minitest::Test
    def test_every_alibi_file_passing_is_passed
      assert_equal(ExitStatus::PASSED, ExitStatus.of([true, true], named: 2))
    end

    def test_no_alibi_file_named_is_passed
      assert_equal(ExitStatus::PASSED, ExitStatus.of([], named: 0))
    end

    def test_one_failure_among_passes_is_failed
      assert_equal(ExitStatus::FAILED, ExitStatus.of([true, false, true], named: 3))
    end

    def test_a_file_that_could_not_be_read_is_errored_even_when_every_other_passed
      assert_equal(ExitStatus::ERRORED, ExitStatus.of([true], named: 2))
    end

    def test_an_error_outweighs_a_failure
      assert_equal(ExitStatus::ERRORED, ExitStatus.of([false], named: 2))
    end

    def test_the_statuses_are_the_numbers_a_script_reads
      assert_equal(
        [0, 1, 2, 130],
        [
          ExitStatus::PASSED,
          ExitStatus::FAILED,
          ExitStatus::ERRORED,
          ExitStatus::INTERRUPTED,
        ]
      )
    end
  end
end
