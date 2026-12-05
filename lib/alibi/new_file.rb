# frozen_string_literal: true

require "fileutils"
require "securerandom"

module Alibi
  class NewFile
    def initialize(name, folder:, rename: File.method(:rename), random: SecureRandom)
      @name = name
      # Not `File.expand_path`, which reads `~x` as the home folder of a user, and fails when no user has that name.
      @path = File.absolute_path(name, folder)
      @whole = WholeWrite.new(@path, rename:, random:)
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
      @whole.write(text)
    rescue SystemCallError => e
      raise(Error, "can't write #{@name}: #{SystemReason.new(e)}")
    end
  end
end
