# frozen_string_literal: true

module Alibi
  class FormatNodes
    def initialize(nodes)
      @nodes = nodes
      freeze
    end

    def vet(nodes, owner, others = {})
      nodes.known(@nodes.to_h(&:pair).merge(others), owner)
      @nodes.each { |node| node.vet(nodes) }
    end

    def check(nodes, values)
      @nodes.each { |node| node.check(nodes, values) }
    end

    def nodes(values)
      @nodes.filter_map { |node| node.node(values) }
    end
  end
end
