# frozen_string_literal: true

require "sealed_text"
require "test_helper"
require "tmpdir"

module Alibi
  class AlibiFileReaderTest < Minitest::Test
    include(SealedText)

    def test_reads_and_parses_an_alibi_file
      Dir.mktmpdir("alibi-file-reader-") do |folder|
        path = File.join(folder, "todos.kdl")
        File.write(path, sealed(%(files "lib/**/*.rb"\npattern "TODO"\n)))

        assert_instance_of(AlibiFile, AlibiFileReader.new(path, "todos.kdl").alibi_file)
      end
    end

    def test_says_why_it_cannot_read_a_file_that_is_missing
      reader = AlibiFileReader.new(File.join(Dir.tmpdir, "no-such-alibi.kdl"), "no-such-alibi.kdl")
      error = assert_raises(Error) { reader.alibi_file }

      assert_equal("can't read the alibi file: no such file or directory", error.message)
    end

    def test_refuses_an_alibi_file_written_by_hand_with_the_name_the_command_line_gave
      Dir.mktmpdir("alibi-file-reader-") do |folder|
        path = File.join(folder, "todos.kdl")
        File.write(path, %(files "lib/**/*.rb"\npattern "TODO"\n))
        error = assert_raises(Error) { AlibiFileReader.new(path, "config/todos.kdl").alibi_file }

        assert_includes(error.message, "run alibi init config/todos.kdl --files=GLOB --pattern=REGEX")
        assert_includes(error.message, "then run alibi add config/todos.kdl, which walks each match")
      end
    end
  end
end
