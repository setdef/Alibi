# frozen_string_literal: true

module Alibi
  class CanonicalForm
    class Block
      def initialize(items)
        @items = items
        freeze
      end

      def written
        @items.sum("") { |item| item.written("") }
      end
    end
  end
end
