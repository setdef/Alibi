# frozen_string_literal: true

module Alibi
  class ExistingFile
    def self.read(name, folder:, rename: File.method(:rename))
      # Not `File.expand_path`, which reads `~x` as the home folder of a user, and fails when no user has that name.
      # The path of the file a symlink stands for, since a rename over the symlink would replace the symlink itself.
      path = File.realpath(File.absolute_path(name, folder))
      # A plain rename, since the file is replaced on purpose, once it is as it was read.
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
      parsed = named { AlibiFile.parse(@bytes) }
      raise(Error, by_hand) if parsed.by_hand?

      parsed
    end

    def write(text)
      # A person may spend minutes answering, so the file is read again, as late as it can be.
      raise(Error, changed) unless File.binread(@path) == @bytes

      @whole.write(text)
    rescue SystemCallError => e
      raise(Error, "can't write #{@name}: #{SystemReason.new(e)}")
    end

    def self.unread(name, error)
      return "#{name}: can't read the alibi file: #{SystemReason.new(error)}" unless error.is_a?(Errno::ENOENT)

      "#{name} doesn't exist: write it first with alibi init #{FileWord.new(name)} --files GLOB --pattern REGEX"
    end
    private_class_method(:unread)

    private def named
      yield
    rescue Error => e
      # As a check names the alibi file in an error about it.
      raise(Error, "#{@name}: #{e.message}")
    end

    private def by_hand
      # No command seals an alibi file written by hand as it stands, so its alibis can't be told from an edit.
      "#{@name} was written by hand, and Alibi changes only an alibi file that alibi init wrote, sealed: write a new " \
        "one with alibi init, and add each alibi to it with alibi add"
    end

    private def changed
      "#{@name} changed since Alibi read it, so nothing was written: run the command again"
    end
  end
end
