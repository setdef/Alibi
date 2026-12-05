# frozen_string_literal: true

require "test_helper"

# An alibi file that a test writes as short KDL, with its `files`, its `pattern`, and an `alibi` node for each match
# with a `snippet`, a `reason`, and an `occurrence` when it needs one, as the text of an alibi file in format 1, which
# is the only format Alibi reads: with an about, the answers `tried`, `evidence`, and `unfixable` that no test of a
# check or a list looks into, and the IDs and the seal that Alibi writes.
module SealedText
  ABOUT = "Bans the pattern."
  ANSWERS = { tried: "Tried it.", evidence: "Evidence.", unfixable: "Unfixable." }.freeze
  # The lines that a list shows for the answers that come before the reason.
  BEFORE_REASON = ["  tried:", "  Tried it.", "  evidence:", "  Evidence.", "  unfixable:", "  Unfixable."].freeze
  public_constant(:ABOUT, :ANSWERS, :BEFORE_REASON)

  # The alibi file that +short+ stands for, in format 1.
  def self.of(short)
    kdl = Alibi::AlibiFile::KdlReader.new(short).nodes
    nodes = Alibi::AlibiFile::Nodes.new(kdl.map { Alibi::AlibiFile::Node.new(it) })
    Alibi::Formats.one.write(alibi_file(nodes))
  end

  def self.alibi_file(nodes)
    Alibi::AlibiFile.new(
      glob: Alibi::Glob.new(nodes.string(:files)),
      pattern: Alibi::Pattern.new(nodes.string(:pattern)),
      alibis: nodes.named(:alibi).map { alibi(it) },
      about: ABOUT
    )
  end

  def self.alibi(node)
    children = node.children
    Alibi::AlibiFile::Alibi.new(
      path: node.path,
      snippet: Alibi::Snippet.new(children.string(:snippet)),
      answers: ANSWERS.merge(reason: children.string(:reason)),
      occurrence: children.integer(:occurrence)
    )
  end
  private_class_method(:alibi_file, :alibi)

  # What a list of alibis that #sealed wrote shows, without the answers `tried`, `evidence`, and `unfixable`, which the
  # tests of the layout of a snippet and a reason don't look into. +list+ is its text, or its lines.
  def self.without_answers(list)
    text = list.is_a?(String) ? list : list.join("\n")
    shown = text.gsub(
      BEFORE_REASON.map { "#{it}\n" }
      .join,
      ""
    )
    list.is_a?(String) ? shown : shown.split("\n", -1)
  end

  # The text of a list, without the answers `tried`, `evidence`, and `unfixable`.
  def without_answers(text)
    SealedText.without_answers(text)
  end

  # The answers that a list shows for an alibi that #sealed wrote, with the lines of its reason.
  def self.listed(reason)
    [*ANSWERS.map { |name, text| [name.to_s, [text]] }, ["reason", reason]]
  end

  # An alibi file in format 1 that holds only an about and +nodes+, sealed, for a test of what Alibi refuses in one.
  def self.nodes(nodes)
    ended = nodes.end_with?("\n") ? nodes : "#{nodes}\n"
    Alibi::Seal.new("format 1\n\nabout \"#{ABOUT}\"\n#{ended}").sealed
  end

  # The alibi file that +short+ stands for, in format 1.
  def sealed(short)
    SealedText.of(short)
  end

  # The alibi file in format 1 that holds only an about and +nodes+, sealed.
  def sealed_nodes(nodes)
    SealedText.nodes(nodes)
  end
end
