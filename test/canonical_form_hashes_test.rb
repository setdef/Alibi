# frozen_string_literal: true

require "test_helper"

module Alibi
  class CanonicalFormHashesTest < Minitest::Test
    Hashes = CanonicalForm::Hashes
    public_constant(:Hashes)

    def test_is_one_hash_when_the_quotes_never_come_before_a_hash
      assert_equal("#", Hashes.new("a #b", '"""').to_s)
    end

    def test_is_one_more_than_the_longest_run_of_hashes_after_the_quotes
      assert_equal("###", Hashes.new(%(a """# b """## c "#### d), '"""').to_s)
    end

    def test_counts_the_runs_after_the_quotes_it_is_given_each_time
      first = Hashes.new(%(a"#b), '"')
      second = Hashes.new(%(a"#b), '"""')

      assert_equal(["##", "#"], [first.to_s, second.to_s])
    end

    def test_counts_a_run_after_a_quote_that_a_fourth_quote_follows
      assert_equal("##", Hashes.new('""""#', '"""').to_s)
    end
  end
end
