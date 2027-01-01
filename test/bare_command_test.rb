# frozen_string_literal: true

require "test_helper"

module Alibi
  class BareCommandTest < Minitest::Test
    PAGES = Object.new.tap do |spec|
      spec.define_singleton_method(:help) { |command = nil| "page of #{command.inspect}\n" }
    end
    private_constant(:PAGES)

    def test_its_message_says_which_command_needs_arguments
      assert_equal("init needs arguments, and the command line has none", BareCommand.new("init").message)
    end

    def test_it_explains_itself_as_the_page_of_its_command_and_no_fault_or_hint
      err = StringIO.new
      BareCommand.new("init").explain_to(err, PAGES, %w[init])

      assert_equal("page of \"init\"\n", err.string)
    end
  end
end
