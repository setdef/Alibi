# frozen_string_literal: true

require "alibi_ids"
require "fileutils"
require "sealed_text"
require "stringio"
require "tmpdir"

module Alibi
  module ListIdsFixtures
    include(SealedText)

    TOTAL = SealedText.of(<<~KDL)
      files "src/**/*.c"
      pattern "NOLINT"

      alibi "src/invoice.c" {
        snippet "total = sum(lines) // NOLINT"
        reason "`total` mirrors the tax authority's worksheet."
      }

      alibi "src/tax.c" {
        snippet "rate = 0.2 // NOLINT"
        reason "The rate is set by law."
      }
    KDL
    TOTAL_LINES = <<~OUT.freeze
      alibi #{AlibiIds.id('total = sum(lines) // NOLINT', path: 'src/invoice.c')} src/invoice.c
        total = sum(lines) // NOLINT
        tried:
        Tried it.
        evidence:
        Evidence.
        unfixable:
        Unfixable.
        reason:
        `total` mirrors the tax authority's worksheet.
    OUT
    TAX_LINES = <<~OUT.freeze
      alibi #{AlibiIds.id('rate = 0.2 // NOLINT', path: 'src/tax.c')} src/tax.c
        rate = 0.2 // NOLINT
        tried:
        Tried it.
        evidence:
        Evidence.
        unfixable:
        Unfixable.
        reason:
        The rate is set by law.
    OUT
    TOTAL_ID = AlibiIds.id("total = sum(lines) // NOLINT", path: "src/invoice.c")
    TAX_ID = AlibiIds.id("rate = 0.2 // NOLINT", path: "src/tax.c")
    # Their IDs for lib/a.rb share seven digits.
    SEVEN = %w[x46196 x61974].freeze
    public_constant(:TOTAL, :TOTAL_LINES, :TAX_LINES, :TOTAL_ID, :TAX_ID, :SEVEN)

    def setup
      @out = StringIO.new
      @err = StringIO.new
      @folder = Dir.mktmpdir("alibi-list-ids-")
    end

    def teardown
      FileUtils.remove_entry(@folder)
    end

    private def write(path, text)
      File.write(File.join(@folder, path), text)
    end

    private def run_with(*arguments)
      CommandLine.new(out: @out, err: @err, folder: @folder, project: Object.new).run(arguments)
    end
  end
end
