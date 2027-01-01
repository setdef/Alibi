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
      @link.call(from, to)
    rescue Errno::EEXIST
      raise(@taken.call)
    rescue SystemCallError => e
      # macOS gives ENOTSUP for exFAT and FAT32. Nobody has checked what Linux and Windows give for them.
      raise unless NO_LINKS.include?(e.class)

      rename(from, to)
    end

    private def rename(from, to)
      raise(@taken.call) if File.exist?(to) || File.symlink?(to)

      @rename.call(from, to)
    end
  end
end
