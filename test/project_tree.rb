# frozen_string_literal: true

require "scratch_folder"
require "test_helper"

# A tree of real files, with a folder of each kind that Alibi skips, and links that it never follows.
module ProjectTree
  ROOT = ScratchFolder.make("alibi-project-")
  OUTSIDE = ScratchFolder.make("alibi-outside-")
  public_constant(:ROOT)
  private_constant(:OUTSIDE)

  FILES = <<~FILES.split("\n")
    .config/c.yml
    .hidden
    README
    lib/a.rb
    lib/deep/er/b.rb
    lib/tmp/t.rb
    lib/vendor/v.rb
    build/out.rb
    .git/config
    node_modules/m.js
    lib/node_modules/n.js
    tmp/t.rb
    target/debug/gen.rs
    crates/a/target/t.rs
    vendor/gem/lib/g.rb
    vendor/gem/node_modules/o.js
    vendor/other/p.rb
    node_modules/a/node_modules/q.js
  FILES
  private_constant(:FILES)

  ScratchFolder.write(ROOT, FILES.map { |path| [path, "#{path}\n"] })
  FileUtils.mkdir_p(File.join(ROOT, "empty"))
  ScratchFolder.write(OUTSIDE, [["secret.txt", "6\n"]])
  File.symlink(OUTSIDE, File.join(ROOT, "linked_folder"))
  File.symlink(File.join(OUTSIDE, "secret.txt"), File.join(ROOT, "lib/linked_file.txt"))
  File.symlink("lib", File.join(ROOT, "linked_inside"))

  # What the glob +text+ matches of the files the walk lists for it.
  def self.matched(text)
    glob = Alibi::Glob.new(text).alternatives
    glob.select(Alibi::Project.new(ROOT).paths(glob))
  end
end
