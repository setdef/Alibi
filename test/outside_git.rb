# frozen_string_literal: true

require "fileutils"
require "minitest"
require "tmpdir"

# Scratch folders that no git working tree holds, for tests of what Alibi does outside one.
module OutsideGit
  # A new folder under the system's temporary folder, removed when the run ends. It raises
  # when git finds a working tree there, since a test outside one would then run inside one.
  def self.folder(prefix)
    folder = File.realpath(Dir.mktmpdir(prefix))
    Minitest.after_run { FileUtils.remove_entry(folder) }
    return folder unless system("git", "-C", folder, "rev-parse", out: File::NULL, err: File::NULL)

    raise(IOError, "#{folder} is inside a git working tree: point TMPDIR at a folder that isn't")
  end

  def self.write(root, files)
    files.each do |path, text|
      FileUtils.mkdir_p(File.dirname(File.join(root, path)))
      File.binwrite(File.join(root, path), text)
    end
  end
end
