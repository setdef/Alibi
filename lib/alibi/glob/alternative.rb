# frozen_string_literal: true

module Alibi
  class Glob
    class Alternative
      FLAGS = File::FNM_PATHNAME | File::FNM_DOTMATCH
      private_constant(:FLAGS)

      def initialize(text)
        @text = text
        freeze
      end

      def match?(path)
        File.fnmatch?(@text, path, FLAGS)
      end
    end
  end
end
