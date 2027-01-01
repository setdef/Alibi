# frozen_string_literal: true

require "alibi_ids"
require "alibi_source"
require "test_helper"

# What the parser refuses in an `alibi` node itself: its path, and which children it has.
class AlibiNodeTest < Minitest::Test
  include AlibiSource
  include(SealedText)

  BODY = %(snippet "x"\n  reason "r"\n)
  PATH = "give the `alibi` node one string argument, the path of a file, and nothing else but its children"
  NO_ID = 'alibi "a": no `id` node: add one, with the alibi\'s ID'
  NO_SNIPPET = 'alibi "a": no `snippet` node: add one, with lines copied from the file that hold the match'
  NO_REASON = 'alibi "a": no `reason` node: add one, with why the match is necessary there'
  BADLY_PATHED = [
    "alibi",
    %(alibi "a" "b"),
    "alibi 1",
    "alibi #true",
    %(alibi "a" key="v"),
    %(alibi key="v"),
    %((path)alibi "a"),
    %(alibi (path)"a"),
  ].freeze
  private_constant(:BODY, :PATH, :NO_ID, :NO_SNIPPET, :NO_REASON, :BADLY_PATHED)

  def test_an_alibi_node_needs_one_string_path_and_nothing_else_but_children
    BADLY_PATHED.each { |line| assert_error(PATH, sealed_nodes("#{HEAD}#{line} {\n#{OTHERS}  #{BODY}}\n")) }
  end

  def test_a_path_outside_the_project_root_is_an_error
    absolute = "#{AlibiIds.called('x', path: '/etc/x')} has the path \"/etc/x\", which is absolute: write it " \
      "from the folder where Alibi runs"
    outside = "#{AlibiIds.called('x', path: '../x')} has the path \"../x\", which has a \"..\" segment: keep it " \
      "inside the folder where Alibi runs"

    assert_error(absolute, sealed_nodes("#{HEAD}alibi \"/etc/x\" {\n#{OTHERS}  #{BODY}}\n"))
    assert_error(outside, sealed_nodes("#{HEAD}alibi \"../x\" {\n#{OTHERS}  #{BODY}}\n"))
  end

  def test_an_alibi_needs_a_snippet_and_a_reason
    assert_error(NO_SNIPPET, alibi(%(reason "r")))
    assert_error(NO_REASON, alibi(%(snippet "x")))
    assert_error(NO_ID, sealed_nodes("#{HEAD}alibi \"a\"\n"))
  end

  def test_an_alibi_has_each_child_once
    assert_error(
      'alibi "a": more than one `snippet` node: keep one',
      alibi(%(snippet "x"\n  snippet "y"\n  reason "r"))
    )
    assert_error('alibi "a": more than one `reason` node: keep one', alibi(%(snippet "x"\n  reason "r"\n  reason "s")))
    assert_error('alibi "a": more than one `occurrence` node: keep one', alibi("#{BODY}  occurrence 1\n  occurrence 2"))
  end

  def test_an_unknown_child_is_an_error
    assert_error(
      'alibi "a": unknown node `why`: an `alibi` node has only `id`, `snippet`, `occurrence`, `tried`, `evidence`, ' \
        "`unfixable`, and `reason`",
      alibi("#{BODY}  why \"s\"")
    )
  end

  def test_a_file_may_have_only_the_nodes_of_format_one
    assert_error(
      "unknown node `glob`: an alibi file has only `about`, `files`, `pattern`, `alibi`, `format`, and `seal`",
      sealed_nodes(%(glob "a"\nfiles "a"\npattern "x"\n))
    )
  end
end
