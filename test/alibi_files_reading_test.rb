# frozen_string_literal: true

require "fileutils"
require "stringio"
require "test_helper"
require "tmpdir"

class AlibiFilesReadingTest < Minitest::Test
  VALID = %(files "lib/**/*.rb"\npattern "TODO"\n)
  private_constant(:VALID)

  def setup
    @folder = Dir.mktmpdir("alibi-files-")
    @err = StringIO.new
    File.write(File.join(@folder, "a.kdl"), VALID)
    FileUtils.mkdir_p(File.join(@folder, "sub"))
    File.write(File.join(@folder, "sub/b.kdl"), VALID)
    File.write(File.join(@folder, "bad.kdl"), "files\n")
  end

  def teardown
    FileUtils.remove_entry(@folder)
  end

  def test_yields_each_name_with_its_path_in_the_folder_and_its_alibi_file
    yielded = files("a.kdl", "sub/b.kdl").map(nil) { |name, path, alibi_file| [name, path, alibi_file.class] }

    assert_equal(["a.kdl", "sub/b.kdl"].map { |name| [name, File.join(@folder, name), Alibi::AlibiFile] }, yielded)
    assert_empty(@err.string)
  end

  def test_gives_nil_and_an_error_line_for_a_file_that_cannot_be_read_or_is_not_valid_and_goes_on
    assert_equal([nil, nil, "a.kdl"], files("missing.kdl", "bad.kdl", "a.kdl").map(nil) { |name, _path, _file| name })
    assert_equal(<<~ERR, @err.string)
      alibi: missing.kdl: can't read the alibi file: no such file or directory
      alibi: bad.kdl: no `pattern` node: add one, with a regexp
    ERR
  end

  def test_gives_nil_and_an_error_line_when_the_block_raises_an_error
    result = files("a.kdl").map(:failed) { |*| refuse }

    assert_equal([:failed], result)
    assert_equal("alibi: a.kdl: the glob matches nothing\n", @err.string)
  end

  # A folder or a file of the project that the check can't read raises the system's error, not Alibi's.
  def test_gives_nil_and_an_error_line_when_the_block_cannot_read_a_file_of_the_project
    result = files("a.kdl").map(:failed) { |*| deny }

    assert_equal([:failed], result)
    assert_equal("alibi: a.kdl: Permission denied - lib/a.rb\n", @err.string)
  end

  private def refuse
    raise(Alibi::Error, "the glob matches nothing")
  end

  private def deny
    raise(Errno::EACCES, "lib/a.rb")
  end

  private def files(*names)
    Alibi::AlibiFiles.new(names, folder: @folder, err: @err)
  end
end
