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
  end
end
