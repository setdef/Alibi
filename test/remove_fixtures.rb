# frozen_string_literal: true

require "add_fixtures"

# What the tests of `alibi remove FILE ID ...` need beyond what the tests of `alibi add` do: an alibi file that
# alibi init wrote with three alibis for lib/a.rb, and the IDs that a message shows for them.
module RemoveFixtures
  include AddFixtures

  TAX = "def tax # TODO # TODO"
  public_constant(:TAX)

  def setup
    super
    write("todo.kdl", Alibi::Formats.one.write(alibi_file(*alibis)))
  end

  # An alibi for the match on the first line, and one for each of the two that share the line of `tax`.
  private def alibis
    [
      alibi(SNIPPET),
      alibi(TAX, answers: ANSWERS.merge(reason: "The first tax."), occurrence: 1),
      alibi(TAX, answers: ANSWERS.merge(reason: "The second tax."), occurrence: 2),
    ]
  end

  private def total_id
    AlibiIds.id(SNIPPET)
  end

  private def first_tax_id
    AlibiIds.id(TAX, occurrence: 1)
  end

  private def second_tax_id
    AlibiIds.id(TAX, occurrence: 2)
  end

  # The alibis for two snippets whose IDs for lib/a.rb share their first seven digits, as test/alibi_id_lengths_test.rb
  # has them, each with a reason of its own.
  private def alike
    %w[x46196 x61974].map { |text| alibi(text, answers: ANSWERS.merge(reason: "Why #{text}.")) }
  end

  # An alibi for the same path, snippet, and occurrence as the first of #alibis, with a reason of its own.
  private def twin
    alibi(SNIPPET, answers: ANSWERS.merge(reason: "The same place."))
  end

  # An alibi file in which a second alibi has the ID of the first.
  private def share_the_total_id
    write("todo.kdl", Alibi::Formats.one.write(alibi_file(alibis.first, twin, alibis[1])))
  end

  private def remove(*)
    run_with("remove", "todo.kdl", *)
  end
end
