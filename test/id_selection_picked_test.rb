# frozen_string_literal: true

require "alibi_ids"
require "sealed_text"
require "test_helper"

# The IDs that the ID starts written on a command line pick, which `alibi remove` takes the alibis out by.
class IdSelectionPickedTest < Minitest::Test
  include(SealedText)

  HEAD = %(files "**/*.rb"\npattern "TODO"\n)
  private_constant(:HEAD)

  def test_the_ids_it_picks_are_the_ids_of_the_alibis_it_lists_each_once
    selection = selection(%w[a b c], [id("c"), id("a"), id("a", length: 20), "0000000"])

    assert_equal(Set.new(%w[a c].map { |text| path_id(text) }), selection.picked)
  end

  def test_with_no_id_written_it_picks_no_id_since_an_id_start_is_what_picks_one
    assert_empty(selection(%w[a b], []).picked)
  end

  private def id(text, length: 7)
    AlibiIds.id(text, path: "lib/#{text}.rb", length:)
  end

  private def path_id(text)
    Alibi::Id.new(path: "lib/#{text}.rb", snippet: Alibi::Snippet.new(text), occurrence: nil)
  end

  private def selection(snippets, written)
    alibis = snippets.map do |text|
      %(alibi "lib/#{text}.rb" {\n  snippet "#{text}"\n  reason "Why #{text}."\n}\n)
    end
    Alibi::IdSelection.new(Alibi::AlibiFile.parse(sealed("#{HEAD}#{alibis.join}")), written)
  end
end
