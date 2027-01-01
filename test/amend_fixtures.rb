# frozen_string_literal: true

require "remove_fixtures"

module Alibi
  module AmendFixtures
    include RemoveFixtures

    NEW_ANSWERS = {
      tried: "Split total into three methods; the auditor's check fails.",
      evidence: "Issue #44.",
      unfixable: "The worksheet fixes the order of its lines, and the auditor reads them in it.",
      reason: "total follows worksheet 7, line by line.",
    }.freeze
    public_constant(:NEW_ANSWERS)

    private def amended(**changed)
      amended = alibi(SNIPPET, answers: ANSWERS.merge(changed))
      alibi_file(amended, *alibis.drop(1))
    end

    private def amend(*, id: total_id, **)
      run_with("amend", "todo.kdl", id, *, **)
    end

    private def new_answer_flags(answers = NEW_ANSWERS)
      answer_flags(answers)
    end
  end
end
