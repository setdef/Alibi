# frozen_string_literal: true

require "alibi_ids"
require "fileutils"
require "stringio"
require "test_helper"
require "tmpdir"

class ListingTest < Minitest::Test
  TOTAL = <<~KDL
    files "src/**/*.c"
    pattern "NOLINT"

    alibi "src/invoice.c" {
      snippet "total = sum(lines) // NOLINT"
      reason "`total` mirrors the tax authority's worksheet."
    }
  KDL
  private_constant(:TOTAL)

  def setup
    @out = StringIO.new
    @err = StringIO.new
    @folder = Dir.mktmpdir("alibi-listing-")
  end

  def teardown
    FileUtils.remove_entry(@folder)
  end

  def test_writes_the_alibis_of_each_alibi_file_it_could_read_and_passes_when_it_read_them_all
    File.write(File.join(@folder, "a.kdl"), TOTAL)

    assert_equal(0, listing("a.kdl").run)
    assert_equal(<<~OUT, @out.string)
      alibi #{AlibiIds.id('total = sum(lines) // NOLINT', path: 'src/invoice.c')} src/invoice.c
        total = sum(lines) // NOLINT
        reason:
        `total` mirrors the tax authority's worksheet.
    OUT
    assert_empty(@err.string)
  end

  def test_still_writes_the_alibis_of_the_others_when_one_could_not_be_read_and_errors
    File.write(File.join(@folder, "a.kdl"), TOTAL)

    assert_equal(2, listing("missing.kdl", "a.kdl").run)
    assert_includes(@out.string, "alibi ")
    assert_equal("alibi: missing.kdl: can't read the alibi file: no such file or directory\n", @err.string)
  end

  private def listing(*names)
    Alibi::Listing.new(Alibi::AlibiFiles.new(names, folder: @folder, err: @err), out: @out)
  end
end
