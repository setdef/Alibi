# frozen_string_literal: true

module Alibi
  class Format
    def initialize(top, alibi)
      @top = top
      @alibi = alibi
      freeze
    end

    def vet(nodes, frame = {})
      @top.vet(nodes, "an alibi file", alibi: "an alibi", **frame)
    end

    def alibis(nodes)
      alibi_nodes(nodes).map(&:alibi)
    end

    def check(nodes, alibi_file)
      values = alibi_file.alibi_values
      alibi_nodes(nodes).each_with_index { |node, index| node.check(values[index].last) }
    end

    def blocks(alibi_file)
      alibis = alibi_file.alibi_values.map { |path, values| [alibi(path, values)] }
      [@top.nodes(alibi_file.values), *alibis]
    end

    private def alibi_nodes(nodes)
      nodes.named(:alibi).map { |node| AlibiFile::AlibiNode.new(node, @alibi) }
    end

    private def alibi(path, values)
      CanonicalForm::Node.new("alibi", [CanonicalForm::Quoted.new(path)], @alibi.nodes(values))
    end
  end
end
