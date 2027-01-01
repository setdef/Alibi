# frozen_string_literal: true

module Alibi
  class Glob
    class Alternative
      FLAGS = File::FNM_PATHNAME | File::FNM_DOTMATCH
      UNSURE = /[\[\\]/
      private_constant(:FLAGS, :UNSURE)

      def initialize(text)
        @text = text
        @folders = text.split("/", -1)[0...-1].to_a
        # Only the folders that can be judged for certain: a wrong guess would leave files out of the check.
        @fixed = @folders.take_while { |segment| segment != "**" && !UNSURE.match?(segment) }
        freeze
      end

      def match?(path)
        File.fnmatch?(@text, path, FLAGS) && open?(Folders.names(path)[0...-1].to_a)
      end

      def enters?(folder)
        names = Folders.names(folder)
        open?(names) && reaches?(names)
      end

      private def open?(names)
        Folders.new(names).open_to?(@folders)
      end

      private def reaches?(names)
        (@fixed != @folders || names.size <= @fixed.size) &&
          names.zip(@fixed).all? { |name, segment| !segment || File.fnmatch?(segment, name, FLAGS) }
      end
    end
  end
end
