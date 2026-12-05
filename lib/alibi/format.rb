# frozen_string_literal: true

module Alibi
  class Format
    CHANGED = "something other than Alibi changed the alibi file; undo that change"
    public_constant(:CHANGED)

    def initialize(top, alibi, frame = [])
      @top = top
      @alibi = alibi
      @frame = frame
      freeze
    end

    def vet(nodes)
      @top.vet(nodes, "an alibi file", [:alibi, *@frame])
    end

    def alibi_nodes(nodes)
      AlibiFile::AlibiNodes.new(nodes.named(:alibi), @alibi)
    end
  end
end
