# frozen_string_literal: true

module Alibi
  class Project
    def initialize(root)
      # In the C locale, the root and every name under it would be bytes, which never match a glob's UTF-8.
      @root = root.dup.force_encoding(Encoding::UTF_8)
      freeze
    end

    def paths(glob)
      reading { FoundFiles.new(@root, glob).paths }
    end

    def file(path)
      ProjectFile.new(path, reading { File.binread(File.join(@root, path)) })
    end

    private def reading
      yield
    rescue SystemCallError => e
      raise(Error, e.message)
    end
  end
end
