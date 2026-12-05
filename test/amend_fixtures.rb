# frozen_string_literal: true

require "remove_fixtures"

# What the tests of `alibi amend FILE ID` need beyond what the tests of `alibi remove` do: the alibi file with its
# three alibis, the answers they hold, and new answers to give.
module AmendFixtures
  include RemoveFixtures

  NEW_ANSWERS = {
    tried: "Split total into three methods; the auditor's check fails.",
    evidence: "Issue #44.",
    unfixable: "The worksheet fixes the order of its lines, and the auditor reads them in it.",
    reason: "total follows worksheet 7, line by line.",
  }.freeze
  public_constant(:NEW_ANSWERS)

  # The alibi file with the alibi for the first match amended: the answers in +changed+ in the place of the old ones.
  private def amended(**changed)
    amended = alibi(SNIPPET, answers: ANSWERS.merge(changed))
    alibi_file(amended, *alibis.drop(1))
  end

  private def amend(*, id: total_id, **)
    run_with("amend", "todo.kdl", id, *, **)
  end

  # The flags that give each answer of +answers+ from a file of its own.
  private def new_answer_flags(answers = NEW_ANSWERS)
    answer_flags(answers)
  end
end
