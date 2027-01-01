# frozen_string_literal: true

require "test_helper"

module Alibi
  class NamesAlibiFileTest < Minitest::Test
    REQUESTS = [
      ["init", InitRequest],
      ["add", AddRequest],
      ["amend", AmendRequest],
      ["remove", RemoveRequest],
    ].freeze
    private_constant(:REQUESTS)

    def test_every_request_that_writes_an_alibi_file_names_the_first_one_the_command_line_names
      REQUESTS.each do |command, request|
        parsed = ParsedCommandLine.new(command:, files_before_separator: ["a.kdl"], files_after_separator: ["b.kdl"])

        assert_equal("a.kdl", request.new(parsed).alibi_file, command)
      end
    end

    def test_the_alibi_file_after_a_separator_is_named_when_none_is_before_it
      parsed = ParsedCommandLine.new(command: "remove", files_after_separator: ["b.kdl"])

      assert_equal("b.kdl", RemoveRequest.new(parsed).alibi_file)
    end

    def test_a_request_with_no_alibi_file_names_the_empty_text
      REQUESTS.each do |command, request|
        assert_equal("", request.new(ParsedCommandLine.new(command:)).alibi_file, command)
      end
    end
  end
end
