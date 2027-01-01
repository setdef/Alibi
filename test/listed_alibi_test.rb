# frozen_string_literal: true

require "test_helper"

module Alibi
  class ListedAlibiTest < Minitest::Test
    def test_an_alibi_is_a_line_with_its_id_and_path_then_its_snippet_and_its_reason_indented_by_two_spaces
      listed = ListedAlibi.new("0a916d4", "lib/a.rb", ["x # TODO", "y"], [["reason", ["Why,", "and why."]]])

      assert_equal(["alibi 0a916d4 lib/a.rb", "  x # TODO", "  y", "  reason:", "  Why,", "  and why."], listed.lines)
    end

    def test_its_heading_is_the_line_with_its_id_and_path_that_the_listing_starts_with
      listed = ListedAlibi.new("0a916d4", "lib/a.rb", ["x"], [["reason", ["Why."]]])

      assert_equal("alibi 0a916d4 lib/a.rb", listed.heading)
      assert_equal(listed.heading, listed.lines.first)
    end

    def test_a_blank_line_of_the_snippet_or_the_reason_is_only_the_indent
      listed = ListedAlibi.new("0a916d4", "lib/a.rb", ["x", ""], [["reason", ["Why.", "", "Again."]]])

      assert_equal(["alibi 0a916d4 lib/a.rb", "  x", "  ", "  reason:", "  Why.", "  ", "  Again."], listed.lines)
    end
  end
end
