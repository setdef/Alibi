# frozen_string_literal: true

require "test_helper"

module Alibi
  class AdviceTest < Minitest::Test
    def test_names_alibi_add_after_fixing_the_code
      assert_equal(
        "fix the code, or run alibi add todos.kdl PATH:LINE for each match with no alibi",
        Advice.new("todos.kdl").to_s
      )
    end

    def test_names_the_alibi_file_as_a_shell_reads_it
      assert_includes(Advice.new("-a.kdl").to_s, "run alibi add ./-a.kdl PATH:LINE")
    end

    def test_for_a_stale_alibi_names_alibi_remove_then_alibi_add
      assert_equal(
        "run alibi remove todos.kdl b819d75, and, if its match is still there, alibi add todos.kdl PATH:LINE for it",
        Advice.new("todos.kdl").stale("b819d75")
      )
    end

    def test_names_the_alibi_file_in_the_advice_for_a_stale_alibi_as_a_shell_reads_it
      advice = Advice.new("-a.kdl").stale("b819d75")

      assert_includes(advice, "run alibi remove ./-a.kdl b819d75, ")
      assert_includes(advice, "alibi add ./-a.kdl PATH:LINE")
    end

    def test_for_a_stale_alibi_when_the_check_has_no_name_for_the_alibi_file_says_to_remove_it_or_bring_it_up_to_date
      assert_equal("remove it, or bring its path and snippet up to date", Advice.new(nil).stale("b819d75"))
    end

    def test_gives_the_command_line_that_lists_an_alibi_by_the_digits_of_its_id
      assert_equal("alibi list todos.kdl --id b819d75", Advice.new("todos.kdl").listing("b819d75").to_s)
    end

    def test_gives_no_command_line_when_the_check_has_no_name_for_the_alibi_file
      assert_nil(Advice.new(nil).listing("b819d75"))
    end
  end
end
