# frozen_string_literal: true

module Alibi
  class Glob
    class Folders
      SKIPPED = %w[.git node_modules].freeze
      SKIPPED_AT_ROOT = %w[vendor tmp target].freeze
      private_constant(:SKIPPED, :SKIPPED_AT_ROOT)

      def self.names(path)
        # In bytes, since a name that isn't UTF-8 can't be split as text.
        path.b.split("/").map { |name| name.force_encoding(path.encoding) }
      end

      def initialize(names)
        @names = names
        freeze
      end

      def open_to?(spelled)
        # Projects also keep their own code in folders with the names skipped at the root, such as lib/tmp/.
        skipped = (@names & SKIPPED) | (@names.take(1) & SKIPPED_AT_ROOT)
        (skipped - spelled).empty?
      end
    end
  end
end
