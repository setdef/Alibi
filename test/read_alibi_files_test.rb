# frozen_string_literal: true

require "sealed_text"
require "test_helper"

module Alibi
  class ReadAlibiFilesTest < Minitest::Test
    FILE = AlibiFile.parse(SealedText.of(%(files "lib/**/*.rb"\npattern "TODO"\n)))
    private_constant(:FILE)

    def test_it_goes_over_each_name_with_its_alibi_file_in_order
      read = ReadAlibiFiles.new([["a.kdl", FILE], ["b.kdl", FILE]], named: 2)

      assert_equal(["a.kdl", "b.kdl"], read.map { |name, _file| name })
      assert_equal(2, read.count)
    end

    def test_it_is_complete_when_as_many_files_were_read_as_were_named
      assert_predicate(ReadAlibiFiles.new([["a.kdl", FILE]], named: 1), :complete?)
      assert_predicate(ReadAlibiFiles.new([], named: 0), :complete?)
    end

    def test_it_is_not_complete_when_a_file_that_was_named_was_not_read
      refute_predicate(ReadAlibiFiles.new([["a.kdl", FILE]], named: 2), :complete?)
      refute_predicate(ReadAlibiFiles.new([], named: 1), :complete?)
    end
  end
end
