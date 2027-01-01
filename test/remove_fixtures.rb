# frozen_string_literal: true

require "add_fixtures"

module Alibi
  module RemoveFixtures
    include AddFixtures

    TAX = "def tax # TODO # TODO"
    public_constant(:TAX)

    def setup
      super
      write("todo.kdl", Formats.one.write(alibi_file(*alibis)))
    end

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

    private def alike
      # Their IDs for lib/a.rb share seven digits.
      %w[x46196 x61974].map { |text| alibi(text, answers: ANSWERS.merge(reason: "Why #{text}.")) }
    end

    private def twin
      alibi(SNIPPET, answers: ANSWERS.merge(reason: "The same place."))
    end

    private def share_the_total_id
      write("todo.kdl", Formats.one.write(alibi_file(alibis.first, twin, alibis[1])))
    end

    private def remove(*)
      run_with("remove", "todo.kdl", *)
    end
  end
end
