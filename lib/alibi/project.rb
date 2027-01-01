# frozen_string_literal: true

require "find"

module Alibi
  class Project
    def initialize(root)
      # Find gives each name in the encoding of the root. In the C locale Ruby gives the folder where it runs as bytes,
      # and a name in bytes that aren't ASCII never matches a glob, which is UTF-8.
      @root = root.dup.force_encoding(Encoding::UTF_8)
      freeze
    end

    def paths(glob)
      walk(glob, @root.dup).sort
    end

    def file(path)
      ProjectFile.new(path, bytes(File.join(@root, path)))
    end

    private def bytes(path)
      File.binread(path)
    rescue SystemCallError => e
      raise(Unreadable.new(path, e, root: @root))
    end

    private def walk(glob, reached)
      # Find never follows a symlink to a folder. It ignores a folder it can't
      # read unless told not to, and a check that skipped it would pass on files
      # it never saw.
      Find.find(@root, ignore_error: false).filter_map do |path|
        reached.replace(path)
        listed(path, glob)
      end
    rescue SystemCallError => e
      # Find reads a folder right after it gives its path, so what it couldn't read is the last path it gave.
      raise(Unreadable.new(reached, e, root: @root))
    end

    private def listed(path, glob)
      relative = path.delete_prefix(File.join(@root, ""))
      Find.prune if passed_by?(path, relative, glob)
      relative if File.lstat(path).file?
    end

    private def passed_by?(path, relative, glob)
      path != @root && File.lstat(path).directory? && !glob.enters?(relative)
    end
  end
end
