# frozen_string_literal: true

require "fileutils"
require "minitest"
require "tmpdir"

# Folders of real files, for tests of what Alibi finds on disk.
module ScratchFolder
  # A new folder under the system's temporary folder, removed when the run ends.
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
