# frozen_string_literal: true

require "test_helper"

module Alibi
  class RollingHashTest < Minitest::Test
    def test_equal_runs_hash_alike_wherever_they_start
      hashes = RollingHash.new([7, 8, 9, 7, 8])

      assert_equal(hashes.of(0, 2), hashes.of(3, 2))
      assert_equal(RollingHash.new([7, 8]).of(0, 2), hashes.of(3, 2))
    end

    def test_runs_that_differ_hash_apart
      hashes = RollingHash.new([0, 1, 1, 0, 0, 0])

      assert_equal(5, [hashes.of(0, 2), hashes.of(1, 2), hashes.of(2, 2), hashes.of(3, 2), hashes.of(0, 3)].uniq.size)
    end

    def test_an_empty_run_hashes_to_zero
      assert_equal(0, RollingHash.new([4, 5]).of(1, 0))
    end

    def test_hashes_a_run_without_raising_a_number_to_a_power_for_each_run
      hashes = RollingHash.new([4, 5, 6, 7])
      powers = 0
      trace = TracePoint.new(:c_call) { |call| powers += 1 if call.method_id == :pow }
      trace.enable { [[0, 1], [0, 4], [1, 3], [2, 2]].each { |start, size| hashes.of(start, size) } }

      assert_equal(0, powers)
    end
  end
end
