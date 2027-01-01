# frozen_string_literal: true

require "test_helper"

module Alibi
  class BlankAnswersTest < Minitest::Test
    ANSWERS = { about: "Z.", tried: "A.", evidence: "B.", unfixable: "C.", reason: "D." }.freeze
    BLANKS = ["", " ", "\n  \t\n", " 　", " "].freeze
    ADVICE = {
      about: "say what the alibi file bans, and why the project bans it",
      tried: "say what was tried, to fix the code instead",
      evidence: "say what shows that the match is necessary here",
      unfixable: "say why no fix of the code can remove the match",
      reason: "say why its match is necessary here, for a reader who wasn't there",
    }.freeze
    private_constant(:ANSWERS, :BLANKS, :ADVICE)

    def test_names_each_answer_that_is_blank_and_says_what_to_write
      ADVICE.each do |name, advice|
        BLANKS.each do |text|
          assert_equal("has a blank #{name}: #{advice}", BlankAnswers.new(ANSWERS.merge(name => text)).refusal)
        end
      end
    end

    def test_names_the_first_blank_answer_in_order
      answers = ANSWERS.merge(unfixable: " ", evidence: "")

      assert_equal("has a blank evidence: #{ADVICE[:evidence]}", BlankAnswers.new(answers).refusal)
    end

    def test_refuses_nothing_when_no_answer_is_blank
      assert_nil(BlankAnswers.new(ANSWERS).refusal)
      assert_nil(BlankAnswers.new({ reason: "  Waits on #12.\n" }).refusal)
    end
  end
end
