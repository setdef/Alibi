# frozen_string_literal: true

require "memory_project"
require "stringio"
require "test_helper"

module Alibi
  class RequestWritingTest < Minitest::Test
    def setup
      @locating = Locating.new(folder: Dir.pwd, project: MemoryProject.new)
      @asking = Asking.new(stdin: StringIO.new, terminal: false)
    end

    def test_the_command_init_is_asked_for_by_its_request_alone
      request = request(command: "init", flags: { files: ["x"], pattern: ["y"] }, files_before_separator: ["a.kdl"])

      assert_predicate(request.init, :asked?)
      refute_predicate(request.add, :asked?)
    end

    def test_the_command_add_is_asked_for_by_its_request_alone
      request = request(command: "add", flags: { match: ["lib/a.rb:1"] }, files_before_separator: ["a.kdl"])

      assert_predicate(request.add, :asked?)
      refute_predicate(request.init, :asked?)
    end

    def test_init_is_written_by_initializing
      request = request(command: "init", flags: { files: ["x"], pattern: ["y"] }, files_before_separator: ["a.kdl"])

      assert_instance_of(Initializing, request.writing(@locating, @asking, StringIO.new))
    end

    def test_add_is_written_by_adding
      request = request(command: "add", flags: { match: ["lib/a.rb:1"] }, files_before_separator: ["a.kdl"])

      assert_instance_of(Adding, request.writing(@locating, @asking, StringIO.new))
    end

    def test_remove_is_written_by_removing_which_takes_no_answers
      request = request(command: "remove", flags: { id: ["0a916d4"] }, files_before_separator: ["a.kdl"])

      assert_instance_of(Removing, request.writing(@locating, @asking, StringIO.new))
    end

    def test_amend_is_written_by_amending
      request = request(command: "amend", flags: { id: ["0a916d4"] }, files_before_separator: ["a.kdl"])

      assert_instance_of(Amending, request.writing(@locating, @asking, StringIO.new))
    end

    def test_a_check_and_a_list_write_nothing
      assert_nil(request(files_before_separator: ["a.kdl"]).writing(@locating, @asking, StringIO.new))
      assert_nil(request(command: "list").writing(@locating, @asking, StringIO.new))
    end

    private def request(**words)
      Request.new(ParsedCommandLine.new(**words))
    end
  end
end
