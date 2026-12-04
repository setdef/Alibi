# frozen_string_literal: true

module Alibi
  class Format
    def initialize(top, alibi)
      @top = top
      @alibi = alibi
      freeze
    end

    def vet(nodes)
      @top.vet(nodes, "an alibi file", alibi: "an alibi")
    end

    def alibis(nodes)
      nodes.named(:alibi).map { |node| AlibiFile::AlibiNode.new(node, @alibi).alibi }
    end

    def blocks(alibi_file)
      alibis = alibi_file.alibi_values.map { |path, values| [alibi(path, values)] }
      [@top.nodes(alibi_file.values), *alibis]
    end

    private def alibi(path, values)
      CanonicalForm::Node.new("alibi", [CanonicalForm::Quoted.new(path)], @alibi.nodes(values))
    end
  end
end
