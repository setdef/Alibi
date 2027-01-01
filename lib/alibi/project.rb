# frozen_string_literal: true

module Alibi
  class Project
    def initialize(root)
      # Find gives each name in the encoding of the root. In the C locale Ruby gives the folder where it runs as bytes,
      # and a name in bytes that aren't ASCII never matches a glob, which is UTF-8.
      @root = root.dup.force_encoding(Encoding::UTF_8)
      freeze
    end

    def paths(glob)
      FoundFiles.new(@root, glob).paths
    end

    def file(path)
      ProjectFile.new(path, bytes(File.join(@root, path)))
    end

    private def bytes(path)
      File.binread(path)
    rescue SystemCallError => e
      raise(Unreadable.new(path, e, root: @root))
    end
  end
end
