# frozen_string_literal: true

require "alibi_ids"
require "sealed_text"
require "test_helper"

# What a command that writes stops at: every ID start that picks no alibi, or several, all at once.
class IdSelectionRefuseTest < Minitest::Test
  include(SealedText)

  HEAD = %(files "**/*.rb"\npattern "TODO"\n)
  private_constant(:HEAD)

  def test_refuses_each_fault_at_once_as_faults_naming_the_alibi_file
    error = assert_raises(Alibi::Faults) { selection(%w[0000000 0a916d]).refuse("a.kdl") }

    assert_equal(
      [
        "a.kdl: no alibi has an ID that starts with 0000000: run alibi list a.kdl to see the ID of each",
        "a.kdl: \"0a916d\" isn't the start of an ID: write 7 to 64 hexadecimal digits, as alibi list shows them",
      ],
      error.faults
    )
  end

  def test_refuses_nothing_when_every_id_start_picks_an_alibi_and_gives_the_selection_back
    selection = selection([AlibiIds.id("a", path: "lib/a.rb")])

    assert_same(selection, selection.refuse("a.kdl"))
  end

  private def selection(written)
    alibi = %(alibi "lib/a.rb" {\n  snippet "a"\n  reason "Why a."\n}\n)
    Alibi::IdSelection.new(Alibi::AlibiFile.parse(sealed("#{HEAD}#{alibi}")), written)
  end
end
