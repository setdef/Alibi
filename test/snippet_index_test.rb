# frozen_string_literal: true

require "linear_steps"
require "objspace"
require "test_helper"

class SnippetIndexTest < Minitest::Test
  include LinearSteps

  FILE = <<~RUBY
    def a
      x = 1 # TODO
    end

    def b
      x = 1 # TODO
      y = 2
    end
  RUBY
  private_constant(:FILE)

  def test_finds_where_each_of_many_snippets_occurs_at_once
    texts = ["def a", "x = 1 # TODO\nend", "def a", "zzz", "x = 1 # TODO"]
    found = Alibi::SnippetIndex.new(FILE).places_of(snippets(*texts))

    assert_equal([[1..1], [2..3], [], [2..2, 6..6]], found.values)
    assert_equal(snippets(*texts.uniq).map(&:to_s), found.keys.map(&:to_s))
  end

  def test_finds_nothing_for_a_snippet_that_has_a_line_the_file_lacks
    assert_empty(Alibi::SnippetIndex.new(FILE).places(snippet("x = 1 # TODO\nzzz")))
  end

  def test_finds_a_snippet_for_each_line_of_a_file_in_steps_that_grow_with_the_lines
    found = assert_linear_steps(1000) do |size|
      index = Alibi::SnippetIndex.new((0...size).sum("") { "  x = #{it} # TODO\n" })
      many = Array.new(size) { snippet("x = #{it} # TODO") }
      -> { index.places_of(many) }
    end

    assert_equal([[1..1], [2000..2000]], [found[snippet("x = 0 # TODO")], found[snippet("x = 1999 # TODO")]])
  end

  # A table from each run's hash to the lines it starts on costs about 80 bytes a line for each size of run, so a
  # file of 2,000 lines held 30 sizes of them for 4 MB when the index kept them, and keeps none now.
  def test_keeps_nothing_of_a_search_once_it_has_found_where_snippets_occur
    index = Alibi::SnippetIndex.new((0...2000).sum("") { "l#{it}\n" })
    many = (1..30).map { |size| snippet((0...size).sum("") { "l#{it}\n" }) }

    assert_operator(heap_growth { index.places_of(many) }, :<, 1_000_000)
    assert_operator(heap_growth { many.each { |one| index.places(one) } }, :<, 1_000_000)
  end

  private def heap_growth
    GC.start
    before = ObjectSpace.memsize_of_all
    yield
    GC.start
    ObjectSpace.memsize_of_all - before
  end

  private def snippets(*texts)
    texts.map { |text| snippet(text) }
  end

  private def snippet(text)
    Alibi::Snippet.new(text)
  end
end
