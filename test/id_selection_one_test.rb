# frozen_string_literal: true

require "alibi_ids"
require "sealed_text"
require "test_helper"

# The one alibi that a command that changes a single alibi works on, by the ID start written on a command line.
class IdSelectionOneTest < Minitest::Test
  include(SealedText)

  HEAD = %(files "**/*.rb"\npattern "TODO"\n)
  private_constant(:HEAD)

  def test_is_the_id_of_the_one_alibi_the_id_start_picks
    selection = selection(%w[a b], [AlibiIds.id("b", path: "lib/b.rb")])
    id = Alibi::Id.new(path: "lib/b.rb", snippet: Alibi::Snippet.new("b"), occurrence: nil)

    assert_operator(id, :eql?, selection.one("a.kdl"))
  end

  def test_refuses_an_id_start_that_picks_no_alibi_as_faults_naming_the_alibi_file
    error = assert_raises(Alibi::Faults) { selection(%w[a], ["0000000"]).one("a.kdl") }

    assert_equal(
      ["a.kdl: no alibi has an ID that starts with 0000000: run alibi list a.kdl to see the ID of each"], error.faults
    )
  end

  def test_refuses_an_id_that_several_alibis_share_saying_to_take_them_out_and_add_the_alibi_again
    twins = ["Why one.", "Why two."].map { |why| %(alibi "lib/a.rb" {\n  snippet "x"\n  reason "#{why}"\n}\n) }
    start = AlibiIds.id("x", path: "lib/a.rb")
    selection = Alibi::IdSelection.new(Alibi::AlibiFile.parse(sealed("#{HEAD}#{twins.join}")), [start])
    error = assert_raises(Alibi::Error) { selection.one("a.kdl") }

    assert_equal(
      "2 alibis in a.kdl share the ID #{start}, so no command can tell them apart: take them out with alibi remove " \
        "a.kdl #{start}, and write the alibi again with alibi add",
      error.message
    )
  end

  def test_names_the_alibi_file_as_a_shell_reads_it_in_the_command_that_takes_them_out
    twins = ["Why one.", "Why two."].map { |why| %(alibi "lib/a.rb" {\n  snippet "x"\n  reason "#{why}"\n}\n) }
    start = AlibiIds.id("x", path: "lib/a.rb")
    selection = Alibi::IdSelection.new(Alibi::AlibiFile.parse(sealed("#{HEAD}#{twins.join}")), [start])
    error = assert_raises(Alibi::Error) { selection.one("unsafe") }

    assert_includes(error.message, "alibi remove ./unsafe #{start}")
  end

  private def selection(snippets, written)
    alibis = snippets.map do |text|
      %(alibi "lib/#{text}.rb" {\n  snippet "#{text}"\n  reason "Why #{text}."\n}\n)
    end
    Alibi::IdSelection.new(Alibi::AlibiFile.parse(sealed("#{HEAD}#{alibis.join}")), written)
  end
end
