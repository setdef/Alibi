# frozen_string_literal: true

module Alibi
  class Format
    def initialize(top, alibi, frame = {})
      @top = top
      @alibi = alibi
      @frame = frame
      freeze
    end

    def vet(nodes)
      @top.vet(nodes, "an alibi file", alibi: "an alibi", **@frame)
    end

    def alibi_nodes(nodes)
      AlibiFile::AlibiNodes.new(nodes.named(:alibi), @alibi)
    end

    private def blocks(alibi_file)
      alibis = alibi_file.alibi_values.map { |path, values| [alibi(path, values)] }
      [@top.nodes(alibi_file.values), *alibis]
    end

    private def alibi(path, values)
      CanonicalForm::Node.new("alibi", [CanonicalForm::Quoted.new(path)], @alibi.nodes(values))
    end
  end
end
