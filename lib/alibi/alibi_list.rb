# frozen_string_literal: true

module Alibi
  class AlibiList
    def initialize(files)
      @files = files
      # Without a name for one file, since git's textconv gives a temporary file whose name differs on each side of a
      # diff.
      @headed = files.count > 1
      freeze
    end

    def write(out)
      out.puts(lines)
    end

    def lines
      separated = blocks.each_with_index.flat_map { |block, index| index.zero? ? block : ["", *block] }
      separated.map { |line| Escaped.new(line).to_s }
    end

    private def blocks
      @files.flat_map { |(name, file)| listing(name, file) }
    end

    private def listing(name, file)
      alibis = file.listed.map { |id, path, snippet, answers| ListedAlibi.new(id, path, snippet, answers).lines }
      @headed ? headed(name, alibis) : alibis
    end

    private def headed(name, listing)
      first, *others = listing
      first ? [[name, *first], *others] : [[name]]
    end
  end
end
