# frozen_string_literal: true

require "fileutils"
require "securerandom"

module Alibi
  class NewFile
    def initialize(name, folder:, link: File.method(:link), rename: File.method(:rename), random: SecureRandom)
      @name = name
      # Not `File.expand_path`, which reads `~x` as the home folder of a user, and fails when no user has that name.
      @path = File.absolute_path(name, folder)
      # Linking gives the file its name here, and never replaces a file.
      @whole = WholeWrite.new(@path, naming: Linking.new(taken: method(:taken), link:, rename:), random:)
      freeze
    end

    def refuse_taken
      raise(taken) if File.exist?(@path) || File.symlink?(@path)
    end

    def write(text)
      FileUtils.mkdir_p(File.dirname(@path))
      @whole.write(text)
    rescue SystemCallError => e
      raise(Error, "can't write #{@name}: #{SystemReason.new(e)}")
    end

    private def taken
      Error.new("#{@name} exists already: Alibi doesn't replace it, so name another file, or delete this one")
    end
  end
end
