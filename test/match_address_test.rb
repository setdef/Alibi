# frozen_string_literal: true

require "memory_project"
require "test_helper"

# A match address, as alibi add takes it: a path, a line, and a column when several matches start on the line.
class MatchAddressTest < Minitest::Test
  FILE = Alibi::ProjectFile.new("lib/a.rb", "x # TODO\ny # TODO # TODO\nz # DONE\n")
  MATCHES = FILE.matches(/TODO/)
  private_constant(:FILE, :MATCHES)

  def test_a_path_a_line_and_a_column_are_a_match_address
    ["lib/a.rb:2", "lib/a.rb:2:12", "Makefile:1", "lib/a:b.rb:3", "docs/café.md:10:1"].each do |text|
      assert_nil(Alibi::MatchAddress.new(text).refusal, text)
    end
  end

  def test_a_word_without_a_line_is_no_match_address_and_says_what_one_is
    ["lib/a.rb", "lib/a.rb:", "lib/a.rb:0", "lib/a.rb:x", ":2", "lib/a.rb:2:0", "lib/a.rb:-2"].each do |text|
      assert_equal(
        "#{text} isn't a match address: write the path and the line where the match starts, as the check prints " \
          "them, such as lib/invoice.rb:2, and its column after another colon when several start on that line",
        Alibi::MatchAddress.new(text).refusal,
        text
      )
    end
  end

  def test_a_path_that_leaves_the_project_root_is_no_match_address
    assert_equal(
      "the match address ../a.rb:2 has a path that has a \"..\" segment: keep it inside the folder where Alibi runs",
      Alibi::MatchAddress.new("../a.rb:2").refusal
    )
  end

  def test_gives_the_file_of_its_path_in_a_project
    project = MemoryProject.new(["lib/a.rb", "x # TODO\n"])

    file = Alibi::MatchAddress.new("lib/a.rb:1").file_in(project)

    assert_equal(["lib/a.rb:1: x # TODO"], file.matches(/x/).map(&:to_s))
  end

  def test_its_line_is_its_path_and_its_line_without_the_column
    assert_equal("lib/a.rb:2", Alibi::MatchAddress.new("lib/a.rb:2:12").line)
  end

  def test_picks_every_match_on_its_line_without_a_column_and_the_one_at_its_column_with_one
    on_line = MATCHES.drop(1)

    assert_equal([true, true], on_line.map { |match| Alibi::MatchAddress.new("lib/a.rb:2").picks?(match) })
    assert_equal([false, true], on_line.map { |match| Alibi::MatchAddress.new("lib/a.rb:2:12").picks?(match) })
  end

  def test_shows_as_it_was_written
    assert_equal("lib/a.rb:2:12", Alibi::MatchAddress.new("lib/a.rb:2:12").to_s)
  end
end
