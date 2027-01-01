# frozen_string_literal: true

require "format_one_file"
require "memory_project"
require "test_helper"

module Alibi
  class FormatOneReadingTest < Minitest::Test
    include FormatOneFile

    CODE = "def a\n  x # TODO\n  y # TODO # TODO\nend\n"
    LISTED = [
      "  x # TODO",
      "  tried:",
      "  Moved the call into a job.",
      "  evidence:",
      "  Issue #12.",
      "  unfixable:",
      "  The gem has no other entry point.",
      "  reason:",
      "  Waits on #12.",
    ].freeze
    private_constant(:CODE, :LISTED)

    def test_reads_what_alibi_wrote_back_to_the_same_parts
      text = written

      assert_equal(text, Formats.one.write(AlibiFile.parse(text)))
      assert_equal(alibi_file.listed, AlibiFile.parse(text).listed)
    end

    def test_reaches_its_verdict_on_a_project
      verdict = AlibiFile.parse(written).check(MemoryProject.new(["lib/a.rb", CODE]))

      assert_predicate(verdict, :passed?)
      assert_equal(3, verdict.matches_found)
    end

    def test_lists_the_four_answers_in_order_after_the_snippet
      lines = AlibiList.new([["a.kdl", AlibiFile.parse(written)]]).lines

      assert_equal(LISTED, lines.drop(1).take(9))
    end

    def test_each_node_of_format_one_is_required
      {
        about: "no `about` node: add one, with what the alibi file bans, and why the project bans it",
        files: "no `files` node: add one, with the glob of the files to check",
      }.each do |name, message|
        assert_error(message, resealed(written) { |above| above.sub(/^#{name} .*\n(?:    .*\n)*(?:    """#\n)?/, "") })
      end
    end

    def test_each_answer_is_required
      {
        tried: "what was tried, to fix the code instead",
        evidence: "what shows that the match is necessary there",
        unfixable: "why a fix is impossible",
      }.each do |name, holds|
        text = resealed(written) { |above| above.sub(/^    #{name} #"""\n.*?"""#\n/m, "") }

        assert_error(%(alibi "lib/a.rb": no `#{name}` node: add one, with #{holds}), text)
      end
    end

    def test_an_unknown_node_is_an_error_that_names_the_nodes_of_format_one
      assert_error(
        "unknown node `glob`: an alibi file has only `about`, `files`, `pattern`, `alibi`, `format`, and `seal`",
        resealed(written) { |above| above.sub("files ", "glob \"a\"\nfiles ") }
      )
    end

    def test_a_file_with_no_format_node_is_written_by_hand_whatever_nodes_it_holds
      about = "about \"x\"\nfiles \"a\"\npattern \"x\"\n"
      alibi = %(files "a"\npattern "x"\nalibi "a" {\n  id "x"\n}\n)

      [about, alibi].each do |text|
        assert_error(
          "was written by hand, and Alibi reads only an alibi file that it wrote and sealed: " \
            "move it aside, run alibi init FILE.kdl --files=GLOB " \
            "--pattern=REGEX with its glob and pattern, then run alibi add FILE.kdl, which walks each match",
          text
        )
      end
    end
  end
end
