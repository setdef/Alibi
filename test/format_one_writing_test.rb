# frozen_string_literal: true

require "alibi_ids"
require "test_helper"

module Alibi
  class FormatOneWritingTest < Minitest::Test
    SNIPPET = "def total(lines) # TODO: round each line\n  lines.sum"
    ID = AlibiIds.id(SNIPPET, path: "lib/invoice.rb", occurrence: 1)
    ABOVE = <<~KDL.freeze
      // Alibi wrote this file. Change it only with alibi init, add, amend, or remove: an edit by hand breaks its seal.
      format 1

      about #"""
          Every TODO waits on an issue instead.
          """#
      files "lib/**/*.rb"
      pattern #"TODO\\b"#

      alibi "lib/invoice.rb" {
          id "#{ID}"
          snippet #"""
              def total(lines) # TODO: round each line
                lines.sum
              """#
          occurrence 1
          tried #"""
              Split `total` into three methods.
              """#
          evidence #"""
              Worksheet 7, lines 12 to 31.
              """#
          unfixable #"""
              The auditor checks the method against the worksheet line by line.
              """#
          reason #"""
              `total` follows the tax authority's worksheet line by line.
              """#
      }

    KDL
    ABOUT = "Every TODO waits on an issue instead."
    ANSWERS = {
      tried: "Split `total` into three methods.",
      evidence: "Worksheet 7, lines 12 to 31.",
      unfixable: "The auditor checks the method against the worksheet line by line.",
      reason: "`total` follows the tax authority's worksheet line by line.",
    }.freeze
    # Their IDs for lib/a.rb share seven digits.
    SEVEN = %w[x46196 x61974].freeze
    private_constant(:SNIPPET, :ID, :ABOVE, :ABOUT, :ANSWERS, :SEVEN)

    def test_writes_the_whole_file_from_its_parts_with_the_seal_last
      assert_equal("#{ABOVE}#{Seal.new(ABOVE).line}", written(invoice))
    end

    def test_what_it_writes_has_a_seal_that_matches
      assert_equal(:matches, SealedFile.new(written(invoice)).state)
    end

    def test_leaves_out_the_occurrence_of_an_alibi_that_has_none
      refute_includes(written(alibi_file([alibi("x # TODO")])), "occurrence")
    end

    def test_writes_each_alibi_in_a_block_of_its_own_in_the_order_of_the_alibi_file
      text = written(alibi_file([alibi("b # TODO", path: "lib/b.rb"), alibi("a # TODO")]))

      assert_operator(text.index(%(alibi "lib/b.rb")), :<, text.index(%(alibi "lib/a.rb")))
      assert_includes(text, "}\n\nalibi")
    end

    def test_writes_each_id_with_the_digits_that_tell_it_apart_in_the_alibi_file
      text = written(alibi_file(SEVEN.map { |snippet| alibi(snippet) }))

      assert_equal(SEVEN.map { |snippet| AlibiIds.id(snippet, length: 8) }, text.scan(/^    id "(\h+)"$/).flatten)
    end

    def test_writes_a_file_with_no_alibi
      text = written(alibi_file([]))

      assert_match(/pattern #"TODO\\b"#\n\nseal "sha256:\h{64}"\n\z/, text)
    end

    def test_writes_a_snippet_with_the_indent_it_was_copied_with
      text = written(alibi_file([alibi("  def a\n    x # TODO")]))

      assert_includes(text, %(#"""\n          def a\n            x # TODO\n))
    end

    def test_refuses_an_alibi_file_with_no_about
      error = assert_raises(Error) { written(alibi_file([], about: nil)) }

      assert_equal("no `about` to write: it holds what the alibi file bans, and why the project bans it", error.message)
    end

    def test_refuses_an_alibi_without_an_answer_to_each_question
      error = assert_raises(Error) { written(alibi_file([alibi("x # TODO", answers: { reason: "Why." })])) }

      assert_equal("no `tried` to write: it holds what was tried, to fix the code instead", error.message)
    end

    private def invoice
      snippet = Snippet.new(SNIPPET)
      alibi = AlibiFile::Alibi.new(path: "lib/invoice.rb", snippet:, answers: ANSWERS, occurrence: 1)
      AlibiFile.new(glob: Glob.new("lib/**/*.rb"), pattern: Pattern.new('TODO\b'), alibis: [alibi], about: ABOUT)
    end

    private def alibi(snippet, path: "lib/a.rb", answers: ANSWERS.merge(reason: "Why #{snippet}."))
      AlibiFile::Alibi.new(path:, snippet: Snippet.new(snippet), answers:)
    end

    private def alibi_file(alibis, about: ABOUT)
      AlibiFile.new(glob: Glob.new("lib/**/*.rb"), pattern: Pattern.new("TODO\\b"), alibis:, about:)
    end

    private def written(alibi_file)
      Formats.one.write(alibi_file)
    end
  end
end
