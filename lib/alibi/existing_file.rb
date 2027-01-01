# frozen_string_literal: true

module Alibi
  class ExistingFile
    def self.read(name, folder:, rename: File.method(:rename))
      # `File.expand_path` would read a leading `~` as a home folder. `File.realpath` follows a symlink, which a rename
      # would otherwise replace.
      path = File.realpath(File.absolute_path(name, folder))
      new(name, path, File.binread(path), WholeWrite.new(path, naming: rename))
    rescue SystemCallError => e
      raise(Error, unread(name, e))
    end

    def initialize(name, path, bytes, whole)
      @name = name
      @path = path
      @bytes = bytes
      @whole = whole
      freeze
    end

    def alibi_file
      named { AlibiFile.parse(@bytes, name: @name) }
    end

    def write(text)
      # A change between this read and the rename is lost.
      raise(Error, changed) unless File.binread(@path) == @bytes

      @whole.write(text)
      ExistingFile.new(@name, @path, text.b, @whole)
    rescue SystemCallError => e
      raise(Error, "can't write #{@name}: #{SystemReason.new(e)}")
    end

    def self.unread(name, error)
      return "#{name}: can't read the alibi file: #{SystemReason.new(error)}" unless error.is_a?(Errno::ENOENT)

      "#{name} doesn't exist: write it first with alibi init #{FileWord.new(name)} --files=GLOB --pattern=REGEX"
    end
    private_class_method(:unread)

    private def named
      yield
    rescue Error => e
      raise(Error, "#{@name}: #{e.message}")
    end

    private def changed
      "#{@name} changed since Alibi read it, so nothing was written: run the command again"
    end
  end
end
