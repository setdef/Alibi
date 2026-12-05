# frozen_string_literal: true

module Alibi
  class Linking
    NO_LINKS = [Errno::EPERM, Errno::EXDEV, Errno::ENOTSUP, Errno::EOPNOTSUPP, Errno::ENOSYS, Errno::EINVAL].freeze
    private_constant(:NO_LINKS)

    def initialize(taken:, link: File.method(:link), rename: File.method(:rename))
      @taken = taken
      @link = link
      @rename = rename
      freeze
    end

    def call(from, to)
      # A link makes the system refuse a name that is taken, a file, a folder, or a symlink that points nowhere, in
      # the one step that gives the file its name, so that a file that appears at any instant is never replaced.
      @link.call(from, to)
    rescue Errno::EEXIST
      raise(@taken.call)
    rescue SystemCallError => e
      raise unless NO_LINKS.include?(e.class)

      rename(from, to)
    end

    private def rename(from, to)
      # A rename replaces what it finds, so one more look narrows the window that is left, where links fail.
      raise(@taken.call) if File.exist?(to) || File.symlink?(to)

      @rename.call(from, to)
    end
  end
end
