# frozen_string_literal: true

require "fileutils"
require "securerandom"

module Alibi
  class NewFile
    def initialize(name, folder:, rename: File.method(:rename), random: SecureRandom)
      @name = name
      # Not `File.expand_path`, which reads `~x` as the home folder of a user, and fails when no user has that name.
      @path = File.absolute_path(name, folder)
      @rename = rename
      @random = random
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
      # the file whole. Its name starts with a dot and ends in .tmp, so that no check of a folder reads it, and it
      # holds nothing of the file's name, so that it is no longer than a name the system allows when the file's is.
      through(File.join(File.dirname(@path), ".#{@random.hex(8)}.tmp"), text)
    end

    private def through(temporary, text)
      made = false #: bool
      begin
        # File::EXCL makes the system refuse a name that is taken, a symlink included, so that the write never goes
        # through one. The block closes the file before the rename, which Windows needs, and before the removal.
        File.open(temporary, File::WRONLY | File::CREAT | File::EXCL | File::BINARY, 0o666) do |file|
          made = true
          file.write(text)
        end
        @rename.call(temporary, @path)
      ensure
        # Only a file that this made, never one that was in the way.
        FileUtils.rm_f(temporary) if made
      end
    end
  end
end
