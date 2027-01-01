# frozen_string_literal: true

require "test_helper"

module Alibi
  class AlibiFileRefusalTest < Minitest::Test
    def test_refuses_nothing_in_an_alibi_that_is_fine
      assert_nil(refusal)
    end

    def test_refuses_a_path_that_leaves_the_project_root
      assert_match(%r{\Ahas the path "\.\./a\.rb", which }, refusal(path: "../a.rb"))
    end

    def test_refuses_a_blank_answer_and_says_what_to_write
      assert_equal(
        "has a blank reason: say why its match is necessary here, for a reader who wasn't there",
        refusal(answers: { reason: " " })
      )
    end

    def test_refuses_an_occurrence_below_one
      assert_equal("has occurrence 0: count the matches in its snippet from 1", refusal(occurrence: 0))
    end

    def test_names_the_path_before_a_blank_answer_and_a_blank_answer_before_the_occurrence
      assert_match(/\Ahas the path /, refusal(path: "../a.rb", answers: { reason: " " }, occurrence: 0))
      assert_match(/\Ahas a blank reason: /, refusal(answers: { reason: " " }, occurrence: 0))
    end

    private def refusal(path: "lib/a.rb", answers: { reason: "Waits on #12." }, occurrence: nil)
      AlibiFile::Refusal.new(path:, answers:, occurrence:).message
    end
  end
end
