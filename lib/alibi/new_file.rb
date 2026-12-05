# frozen_string_literal: true

require "fileutils"
require "securerandom"

module Alibi
  class NewFile
    def initialize(name, folder:, rename: File.method(:rename))
      @name = name
      @path = File.absolute_path(name, folder)
      @rename = rename
      freeze
    end

    def refuse_taken
      return unless File.exist?(@path) || File.symlink?(@path)

      raise(Error, "#{@name} exists already: Alibi doesn't replace it, so name another file, or delete this one")
    end

    def write(text)
      # Asked again, since the person may have spent minutes in an editor since the first time.
      refuse_taken
      FileUtils.mkdir_p(File.dirname(@path))
      replace_with(text)
    rescue SystemCallError => e
      raise(Error, "can't write #{@name}: #{SystemReason.new(e)}")
    end

    private def replace_with(text)
      # The temporary file is in the folder of the file, so that the rename stays on one file system and replaces
      # the file whole. Its name starts with a dot and ends in .tmp, so that no check of a folder reads it.
      temporary = File.join(File.dirname(@path), ".#{File.basename(@path)}.#{SecureRandom.hex(4)}.tmp")
      through(temporary, text)
    end

    private def through(temporary, text)
      File.open(temporary, File::WRONLY | File::CREAT | File::EXCL | File::BINARY, 0o666) { |file| file.write(text) }
      @rename.call(temporary, @path)
    ensure
      FileUtils.rm_f(temporary)
    end
  end
end
