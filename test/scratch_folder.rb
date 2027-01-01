# frozen_string_literal: true

require "fileutils"
require "minitest"
require "tmpdir"

module ScratchFolder
  def self.make(prefix)
    folder = File.realpath(Dir.mktmpdir(prefix))
    Minitest.after_run { FileUtils.remove_entry(folder) }
    folder
  end

  def self.write(root, files)
    files.each do |path, text|
      FileUtils.mkdir_p(File.dirname(File.join(root, path)))
      File.binwrite(File.join(root, path), text)
    end
  end
end
