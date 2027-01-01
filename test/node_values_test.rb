# frozen_string_literal: true

require "test_helper"

module Alibi
  class NodeValuesTest < Minitest::Test
    def test_gives_the_text_and_the_number_of_a_node_by_its_name
      values = NodeValues.new({ files: "**/*.rb" }, { occurrence: 2 })

      assert_equal("**/*.rb", values.text(:files))
      assert_equal(2, values.number(:occurrence))
    end

    def test_has_no_number_unless_it_was_given_one
      values = NodeValues.new({ files: "**/*.rb" })

      assert_nil(values.number(:occurrence))
      assert_nil(values.text(:occurrence))
    end

    def test_keeps_a_text_and_a_number_of_one_name_apart
      values = NodeValues.new({ occurrence: "two" }, { occurrence: 2 })

      assert_equal("two", values.text(:occurrence))
      assert_equal(2, values.number(:occurrence))
    end
  end
end
