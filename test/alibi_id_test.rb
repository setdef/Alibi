# frozen_string_literal: true

require "alibi_ids"
require "test_helper"

# An alibi's ID: the first seven digits of the SHA-256 digest of its path, its snippet, and its occurrence.
class AlibiIdTest < Minitest::Test
  SNIPPET = "def total(lines)\nx # TODO"
  private_constant(:SNIPPET)

  def test_is_the_first_seven_digits_of_the_digest_of_the_bytes_the_rule_gives
    # `printf 'lib/invoice.rb\0def total(lines)\nx # TODO\0' | shasum -a 256` starts with 190cf0f.
    assert_equal("190cf0f", id(SNIPPET).to_s)
    # `printf 'lib/invoice.rb\0def total(lines)\nx # TODO\0002' | shasum -a 256` starts with 97e3825.
    assert_equal("97e3825", id(SNIPPET, occurrence: 2).to_s)
  end

  def test_is_the_digest_the_rule_gives_for_any_path_snippet_and_occurrence
    [["lib/a.rb", "x", nil], ["a\\b", "x\ny\nz", 1], ["lib/é.rb", "ü # TODO", 12]].each do |path, snippet, occurrence|
      digest = Digest::SHA256.hexdigest([path, snippet, occurrence].join("\0"))

      assert_equal(digest[0, 7], id(snippet, path:, occurrence:).to_s)
      assert_equal(digest[0, 12], id(snippet, path:, occurrence:).prefix(12))
    end
  end

  def test_ignores_the_indent_of_each_line_of_the_snippet
    assert_equal(id("a\nb").to_s, id("  a\n\t\tb").to_s)
  end

  def test_changes_with_the_path_a_line_of_the_snippet_and_the_occurrence
    ids = [id(SNIPPET), id(SNIPPET, path: "lib/b.rb"), id("#{SNIPPET} "), id(SNIPPET, occurrence: 1)]

    assert_equal(ids.size, ids.uniq(&:to_s).size)
  end

  def test_is_the_same_hash_key_as_the_id_of_an_alibi_for_the_same_path_snippet_and_occurrence
    assert_equal({ id(SNIPPET) => 1 }, { id("  #{SNIPPET}") => 1 })
    assert_equal(1, { id(SNIPPET) => 1 }[id(SNIPPET)])
    assert_nil({ id(SNIPPET) => 1 }[id(SNIPPET, occurrence: 1)])
  end

  def test_is_eql_to_the_id_of_an_alibi_for_the_same_path_snippet_and_occurrence_and_to_no_other
    assert_operator(id(SNIPPET), :eql?, id("  #{SNIPPET}"))
    refute_operator(id(SNIPPET), :eql?, id(SNIPPET, occurrence: 1))
    refute_operator(id(SNIPPET), :eql?, id(SNIPPET, path: "lib/b.rb"))
  end

  def test_is_not_eql_to_an_id_that_starts_with_the_same_seven_digits
    # These snippets' IDs for lib/a.rb share seven digits, as test/alibi_id_lengths_test.rb has them.
    refute_operator(id("x46196", path: "lib/a.rb"), :eql?, id("x61974", path: "lib/a.rb"))
  end

  def test_starts_with_the_digits_it_begins_with_in_either_case
    digest = AlibiIds.digest(SNIPPET, path: "lib/invoice.rb")

    assert(id(SNIPPET).start_with?(digest[0, 7]))
    assert(id(SNIPPET).start_with?(digest[0, 7].upcase))
    assert(id(SNIPPET).start_with?(digest))
  end

  def test_starts_with_no_digits_that_differ_from_its_own_or_go_past_them
    digest = AlibiIds.digest(SNIPPET, path: "lib/invoice.rb")
    other = digest.start_with?("0") ? "1" : "0"

    refute(id(SNIPPET).start_with?("#{other}#{digest[1, 6]}"))
    refute(id(SNIPPET).start_with?("#{digest}0"))
  end

  def test_has_sixty_four_digits_to_show_at_most
    assert_equal(64, id(SNIPPET).prefix(100).size)
  end

  private def id(snippet, path: "lib/invoice.rb", occurrence: nil)
    Alibi::Id.new(path:, snippet: Alibi::Snippet.new(snippet), occurrence:)
  end
end
