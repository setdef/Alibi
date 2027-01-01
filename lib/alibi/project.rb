# frozen_string_literal: true

module Alibi
  class Project
    def initialize(root)
      # In the C locale, the root and every name under it would be bytes, which never match a glob's UTF-8.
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
