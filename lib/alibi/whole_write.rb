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
      # In the file's folder, since a rename or a link can't cross file systems. The name is short whatever the file's
      # name is, so the system never refuses it as too long, and it doesn't end in .kdl, so no check reads it.
      through(File.join(File.dirname(@path), ".#{@random.hex(8)}.tmp"), text)
    end

    private def through(temporary, text)
      made = false #: bool
      begin
        # The block closes the file before it gets its name, which Windows needs.
        File.open(temporary, File::WRONLY | File::CREAT | File::EXCL | File::BINARY, 0o666) do |file|
          made = true
          file.write(text)
        end
        @naming.call(temporary, @path)
      ensure
        FileUtils.rm_f(temporary) if made
      end
    end
  end
end
