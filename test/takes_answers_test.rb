# frozen_string_literal: true

require "test_helper"

module Alibi
  class TakesAnswersTest < Minitest::Test
    REQUESTS = [["init", InitRequest], ["add", AddRequest], ["amend", AmendRequest]].freeze
    private_constant(:REQUESTS)

    def test_the_option_is_the_first_value_the_flag_was_written_with
      each_request(flags: { "tried-file": %w[first.txt second.txt] }) do |request|
        assert_equal("first.txt", request.option("tried-file"))
      end
    end

    def test_the_option_of_a_flag_that_is_not_on_the_command_line_is_nothing
      each_request { |request| assert_nil(request.option("tried-file")) }
    end

    def test_an_editor_may_open_unless_the_command_line_says_no_input
      each_request { |request| assert_predicate(request, :input?) }
      each_request(flags: { "no-input": [] }) { |request| refute_predicate(request, :input?) }
    end

    def test_remove_asks_no_question_so_its_request_takes_no_answers
      request = RemoveRequest.new(ParsedCommandLine.new(command: "remove"))

      refute_respond_to(request, :option)
      refute_respond_to(request, :input?)
    end

    private def each_request(flags: {})
      REQUESTS.each { |command, request| yield(request.new(ParsedCommandLine.new(command:, flags:))) }
    end
  end
end
