# frozen_string_literal: true

require "fileutils"
require "sealed_text"
require "stringio"
require "test_helper"
require "tmpdir"

module Alibi
  class AlibiFilesReadingTest < Minitest::Test
    VALID = SealedText.of(%(files "lib/**/*.rb"\npattern "TODO"\n))
    private_constant(:VALID)

    def setup
      @folder = Dir.mktmpdir("alibi-files-")
      @err = StringIO.new
      File.write(File.join(@folder, "a.kdl"), VALID)
      FileUtils.mkdir_p(File.join(@folder, "sub"))
      File.write(File.join(@folder, "sub/b.kdl"), VALID)
      File.write(File.join(@folder, "bad.kdl"), SealedText.nodes(%(files "lib/**/*.rb"\n)))
      File.write(File.join(@folder, "hand.kdl"), %(files "lib/**/*.rb"\npattern "TODO"\n))
    end

    def teardown
      FileUtils.remove_entry(@folder)
    end

    def test_yields_each_name_with_its_path_in_the_folder_and_its_alibi_file
      names = ["a.kdl", "sub/b.kdl"]
      yielded = files(*names).map(:failed) { |name, path, alibi_file| [name, path.to_s, alibi_file.class] }

      assert_equal(["a.kdl", "sub/b.kdl"].map { |name| [name, File.join(@folder, name), AlibiFile] }, yielded)
      assert_empty(@err.string)
    end

    def test_a_name_that_starts_with_a_tilde_is_a_file_of_that_name_and_not_someones_home_folder
      File.write(File.join(@folder, "~a.kdl"), VALID)
      yielded = files("~a.kdl").map(:failed) { |name, path, alibi_file| [name, path.to_s, alibi_file.class] }

      assert_equal([["~a.kdl", File.join(@folder, "~a.kdl"), AlibiFile]], yielded)
    end

    def test_a_name_that_is_a_path_in_a_folder_named_for_a_tilde_is_not_read_from_the_home_folder
      FileUtils.mkdir_p(File.join(@folder, "~"))
      File.write(File.join(@folder, "~", "a.kdl"), VALID)
      yielded = files("~/a.kdl").map(:failed) { |name, path, _alibi_file| [name, path.to_s] }

      assert_equal([["~/a.kdl", File.join(@folder, "~", "a.kdl")]], yielded)
    end

    def test_an_absolute_name_is_its_own_path_whatever_the_folder
      name = File.join(@folder, "sub", "b.kdl")
      yielded = files(name).map(:failed) { |given, path, _alibi_file| [given, path.to_s] }

      assert_equal([[name, name]], yielded)
    end

    def test_a_name_that_starts_with_a_tilde_and_is_no_file_is_a_missing_alibi_file
      assert_equal([:failed], files("~x.kdl").map(:failed) { |*| flunk("read a missing file") })
      assert_equal("alibi: ~x.kdl: can't read the alibi file: no such file or directory\n", @err.string)
    end

    def test_gives_the_failure_and_an_error_line_for_a_file_that_cannot_be_read_or_is_not_valid_and_goes_on
      names = files("missing.kdl", "bad.kdl", "a.kdl").map(:failed) { |name, _path, _file| name }

      assert_equal([:failed, :failed, "a.kdl"], names)
      assert_equal(<<~ERR, @err.string)
        alibi: missing.kdl: can't read the alibi file: no such file or directory
        alibi: bad.kdl: no `pattern` node: add one, with a regexp
      ERR
    end

    def test_an_alibi_file_written_by_hand_gets_the_error_line_that_says_how_to_create_it_anew_with_its_name
      assert_equal([:failed], files("hand.kdl").map(:failed) { |*| flunk("read an alibi file written by hand") })
      assert_equal(
        "alibi: hand.kdl: was written by hand, and Alibi reads only an alibi file that it wrote and sealed: " \
          "move it aside, run alibi init hand.kdl " \
          "--files=GLOB --pattern=REGEX with its glob and pattern, then run alibi add hand.kdl, which walks each " \
          "match\n",
        @err.string
      )
    end

    def test_gives_the_failure_and_an_error_line_when_the_block_raises_an_error
      result = files("a.kdl").map(:failed) { |*| refuse }

      assert_equal([:failed], result)
      assert_equal("alibi: a.kdl: the glob matches nothing\n", @err.string)
    end

    def test_gives_the_failure_and_an_error_line_when_the_block_cannot_read_a_file_of_the_project
      result = files("a.kdl").map(:failed) { |*| deny }

      assert_equal([:failed], result)
      assert_equal("alibi: a.kdl: Permission denied - lib/a.rb\n", @err.string)
    end

    def test_read_gives_the_name_and_alibi_file_of_each_file_that_could_be_read_and_an_error_line_for_each_other
      read = files("missing.kdl", "a.kdl", "bad.kdl", "sub/b.kdl").read
      named = read.map { |name, file| [name, file.class] }

      assert_equal([["a.kdl", AlibiFile], ["sub/b.kdl", AlibiFile]], named)
      assert_equal(<<~ERR, @err.string)
        alibi: missing.kdl: can't read the alibi file: no such file or directory
        alibi: bad.kdl: no `pattern` node: add one, with a regexp
      ERR
    end

    def test_read_gives_none_when_no_file_could_be_read
      assert_empty(files("missing.kdl").read.to_a)
    end

    def test_the_files_read_are_complete_only_when_every_name_was_read
      assert_predicate(files("a.kdl", "sub/b.kdl").read, :complete?)
      refute_predicate(files("a.kdl", "missing.kdl").read, :complete?)
      refute_predicate(files("bad.kdl").read, :complete?)
    end

    def test_counts_the_names_it_was_given_whether_or_not_each_can_be_read
      assert_equal(3, files("a.kdl", "missing.kdl", "bad.kdl").size)
    end

    private def refuse
      raise(Error, "the glob matches nothing")
    end

    private def deny
      raise(Errno::EACCES, "lib/a.rb")
    end

    private def files(*names)
      AlibiFiles.new(names, folder: @folder, err: @err)
    end
  end
end
