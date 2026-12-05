# frozen_string_literal: true

require "fileutils"
require "securerandom"

module Alibi
  class WholeWrite
    def initialize(path, naming: File.method(:rename), random: SecureRandom)
      @path = path
      @naming = naming
      @random = random
      freeze
    end

    def write(text)
      # The temporary file is in the folder of the file, so that giving it the file's name stays on one file system
      # and the file appears whole. Its name starts with a dot and ends in .tmp, so that no check of a folder reads
      # it, and it holds nothing of the file's name, so that it is no longer than a name the system allows when the
      # file's is.
      through(File.join(File.dirname(@path), ".#{@random.hex(8)}.tmp"), text)
    end

    private def through(temporary, text)
      made = false #: bool
      begin
        # File::EXCL makes the system refuse a name that is taken, a symlink included, so that the write never goes
        # through one. The block closes the file before the naming, which Windows needs, and before the removal.
        File.open(temporary, File::WRONLY | File::CREAT | File::EXCL | File::BINARY, 0o666) do |file|
          made = true
          file.write(text)
        end
        @naming.call(temporary, @path)
      ensure
        # Only a file that this made, never one that was in the way.
        FileUtils.rm_f(temporary) if made
      end
    end
  end
end
