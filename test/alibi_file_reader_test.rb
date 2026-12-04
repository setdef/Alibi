# frozen_string_literal: true

require "test_helper"
require "tmpdir"

class AlibiFileReaderTest < Minitest::Test
  def test_reads_and_parses_an_alibi_file
    Dir.mktmpdir("alibi-file-reader-") do |folder|
      path = File.join(folder, "todos.kdl")
      File.write(path, %(files "lib/**/*.rb"\npattern "TODO"\n))

      assert_instance_of(Alibi::AlibiFile, Alibi::AlibiFileReader.new(path).alibi_file)
    end
  end

  def test_says_why_it_cannot_read_a_file_that_is_missing
    reader = Alibi::AlibiFileReader.new(File.join(Dir.tmpdir, "no-such-alibi.kdl"))
    error = assert_raises(Alibi::Error) { reader.alibi_file }

    assert_equal("can't read the alibi file: no such file or directory", error.message)
  end
end
