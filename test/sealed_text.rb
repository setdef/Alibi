# frozen_string_literal: true

require "test_helper"

module Alibi
  module SealedText
    ABOUT = "Bans the pattern."
    ANSWERS = { tried: "Tried it.", evidence: "Evidence.", unfixable: "Unfixable." }.freeze
    BEFORE_REASON = ["  tried:", "  Tried it.", "  evidence:", "  Evidence.", "  unfixable:", "  Unfixable."].freeze
    public_constant(:ABOUT, :ANSWERS, :BEFORE_REASON)

    # Alibi reads only format 1, sealed, so this adds what a test's short KDL leaves out.
    def self.of(short)
      kdl = AlibiFile::KdlReader.new(short).nodes
      nodes = AlibiFile::Nodes.new(kdl.map { AlibiFile::Node.new(it) })
      Formats.one.write(alibi_file(nodes))
    end

    def self.alibi_file(nodes)
      AlibiFile.new(
        glob: Glob.new(nodes.string(:files)),
        pattern: Pattern.new(nodes.string(:pattern)),
        alibis: nodes.named(:alibi).map { alibi(it) },
        about: ABOUT
      )
    end

    def self.alibi(node)
      children = node.children
      AlibiFile::Alibi.new(
        path: node.path,
        snippet: Snippet.new(children.string(:snippet)),
        answers: ANSWERS.merge(reason: children.string(:reason)),
        occurrence: children.integer(:occurrence)
      )
    end
    private_class_method(:alibi_file, :alibi)

    def self.without_answers(list)
      text = list.is_a?(String) ? list : list.join("\n")
      shown = text.gsub(
        BEFORE_REASON.map { "#{it}\n" }
        .join,
        ""
      )
      list.is_a?(String) ? shown : shown.split("\n", -1)
    end

    def without_answers(text)
      SealedText.without_answers(text)
    end

    def self.listed(reason)
      [*ANSWERS.map { |name, text| [name.to_s, [text]] }, ["reason", reason]]
    end

    def self.nodes(nodes)
      ended = nodes.end_with?("\n") ? nodes : "#{nodes}\n"
      Seal.new("format 1\n\nabout \"#{ABOUT}\"\n#{ended}").sealed
    end

    def sealed(short)
      SealedText.of(short)
    end

    def sealed_nodes(nodes)
      SealedText.nodes(nodes)
    end
  end
end
