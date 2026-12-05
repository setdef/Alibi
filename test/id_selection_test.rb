# frozen_string_literal: true

require "alibi_ids"
require "sealed_text"
require "test_helper"

# Which alibis of an alibi file the IDs given on a command line pick, and what is wrong with an ID that picks none or
# several.
class IdSelectionTest < Minitest::Test
  include(SealedText)

  HEAD = %(files "**/*.rb"\npattern "TODO"\n)
  # Snippets whose IDs for the path lib/a.rb share their first seven digits, as test/alibi_id_lengths_test.rb has them.
  SEVEN = %w[x46196 x61974].freeze
  # Snippets found by searching "s1", "s2", and so on, whose IDs for lib/a.rb share seven digits. The first and the last
  # share eight, so a message shows them with nine, and shows the middle one with eight.
  THREE = [["s860474", 9], ["s699418", 8], ["s1075280", 9]].freeze
  private_constant(:HEAD, :SEVEN, :THREE)

  def test_an_id_picks_the_alibi_whose_id_it_starts
    assert_equal(["lib/b.rb"], paths(selection(%w[a b c], [id("b")])))
  end

  def test_an_id_may_be_any_length_up_to_the_whole_digest_and_in_either_case
    ids = [id("a", length: 12), AlibiIds.digest("c", path: "lib/c.rb"), id("b").upcase]

    assert_equal(%w[lib/a.rb lib/b.rb lib/c.rb], paths(selection(%w[a b c], ids)))
  end

  def test_several_ids_pick_their_alibis_in_the_order_the_alibi_file_lists_them_each_once
    selection = selection(%w[c a b], [id("b"), id("c"), id("b", length: 20), id("c").upcase])

    assert_equal(%w[lib/c.rb lib/b.rb], paths(selection))
  end

  def test_with_no_id_every_alibi_is_picked_in_the_order_the_alibi_file_lists_them_and_none_is_a_fault
    selection = selection(%w[b a], [])

    assert_equal(%w[lib/b.rb lib/a.rb], paths(selection))
    assert_empty(selection.faults("a.kdl"))
  end

  def test_each_alibi_that_is_picked_is_listed_as_a_list_shows_it
    selection = selection(%w[a b], [id("a")])

    assert_equal([[id("a"), "lib/a.rb", ["a"], SealedText.listed(["Why a."])]], selection.listed)
  end

  def test_an_id_that_starts_no_alibi_is_a_fault_that_says_which_command_line_shows_the_ids
    selection = selection(%w[a b], [id("a"), "0000000"])

    assert_equal([[id("a"), "lib/a.rb", ["a"], SealedText.listed(["Why a."])]], selection.listed)
    assert_equal(
      ["a.kdl: no alibi has an ID that starts with 0000000: run alibi list a.kdl to see the ID of each"],
      selection.faults("a.kdl")
    )
  end

  def test_a_fault_names_the_alibi_file_as_a_shell_reads_it_which_is_the_same_on_every_system_for_a_path
    selection = selection(%w[a], ["0000000"])

    assert_equal(
      ["unsafe: no alibi has an ID that starts with 0000000: run alibi list ./unsafe to see the ID of each"],
      selection.faults("unsafe")
    )
  end

  def test_an_id_that_starts_the_ids_of_several_alibis_picks_none_and_is_a_fault_that_gives_the_longer_ids
    start = AlibiIds.id(SEVEN.first)
    selection = selection(SEVEN, [start], path: "lib/a.rb")
    longer = SEVEN.map { |text| AlibiIds.id(text, length: 8) }

    assert_empty(selection.listed)
    assert_equal(
      ["a.kdl: #{start} starts the IDs of 2 alibis, #{longer.first} and #{longer.last}: write more of the ID you mean"],
      selection.faults("a.kdl")
    )
  end

  def test_the_longer_ids_of_a_fault_come_in_the_order_the_alibi_file_lists_them_whatever_digits_tell_them_apart
    start = AlibiIds.id(THREE.first.first)
    first, second, third = THREE.map { |text, length| AlibiIds.id(text, length:) }
    selection = selection(THREE.map(&:first), [start], path: "lib/a.rb")

    assert_equal(
      ["a.kdl: #{start} starts the IDs of 3 alibis, #{first}, #{second}, and #{third}: write more of the ID you mean"],
      selection.faults("a.kdl")
    )
  end

  def test_more_digits_of_an_id_than_the_ones_it_shares_pick_one_of_the_alibis
    start = AlibiIds.id(SEVEN.last, length: 8)
    selection = selection(SEVEN, [start], path: "lib/a.rb")

    assert_equal([[start, "lib/a.rb", [SEVEN.last], SealedText.listed(["Why #{SEVEN.last}."])]], selection.listed)
    assert_empty(selection.faults("a.kdl"))
  end

  def test_alibis_with_one_id_are_all_picked_since_no_more_digits_tell_them_apart
    alibis = ["Why one.", "Why two."].map { |why| %(alibi "lib/a.rb" {\n  snippet "x"\n  reason "#{why}"\n}\n) }
    selection = Alibi::IdSelection.new(Alibi::AlibiFile.parse(sealed("#{HEAD}#{alibis.join}")), [AlibiIds.id("x")])

    assert_equal([SealedText.listed(["Why one."]), SealedText.listed(["Why two."])], selection.listed.map(&:last))
    assert_empty(selection.faults("a.kdl"))
  end

  def test_a_value_that_is_not_seven_to_sixty_four_hexadecimal_digits_picks_none_and_is_a_fault_that_says_what_one_is
    ["0a916d", "0a916dg", "f" * 65, "", "0a916d4 ", "-0a916d4", "0a916d4\n", "\n0a916d4"].each do |value|
      selection = selection(%w[a], [value])

      assert_empty(selection.listed, value)
      fault = "a.kdl: #{value.inspect} isn't the start of an ID: " \
        "write 7 to 64 hexadecimal digits, as alibi list shows them"

      assert_equal([fault], selection.faults("a.kdl"), value)
    end
  end

  def test_the_same_id_given_twice_is_one_fault
    assert_equal(1, selection(%w[a], %w[0000000 0000000]).faults("a.kdl").size)
  end

  def test_an_id_that_picks_an_alibi_is_no_fault_and_each_other_id_is_one
    selection = selection(%w[a b], [id("a"), "0000000", id("b")])

    assert_equal(%w[lib/a.rb lib/b.rb], paths(selection))
    assert_equal(1, selection.faults("a.kdl").size)
  end

  private def id(text, length: 7)
    AlibiIds.id(text, path: "lib/#{text}.rb", length:)
  end

  private def paths(selection)
    selection.listed.map { |_id, path, _snippet, _reason| path }
  end

  # The selection of the alibis that +written+ pick in an alibi file with an alibi for each of the snippets, whose files
  # are named for them unless a path is given.
  private def selection(snippets, written, path: nil)
    alibis = snippets.map do |text|
      %(alibi "#{path || "lib/#{text}.rb"}" {\n  snippet "#{text}"\n  reason "Why #{text}."\n}\n)
    end
    Alibi::IdSelection.new(Alibi::AlibiFile.parse(sealed("#{HEAD}#{alibis.join}")), written)
  end
end
