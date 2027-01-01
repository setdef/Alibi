# frozen_string_literal: true

require "project_tree"

# Which folders of a real tree Alibi skips, and which it passes by.
class ProjectSkippedFoldersTest < Minitest::Test
  # What each glob matches, whatever the walk passes by.
  GLOBS = <<~'GLOBS'.split("\n")
    **/*
    *
    **
    lib/**
    lib/**/*.rb
    {lib,vendor/gem}/**/*
    vendor/**/*
    **/vendor/**/*
    node_modules/**/*.js
    **/node_modules/*.js
    vendor/gem/**/*.js
    vend*/**/*
    [v]endor/**/*
    */gem/**/*
    l?b/*/er/*
    lib/*
    tmp/*
    target/**/*
    **/*.rs
    .git/*
    **/t.rb
    {,lib/**/}*.rb
    empty/*
    none/*
    lib\/a.rb
    lib[/]a.rb
    **/**/*.rb
    lib/
    linked_folder/*
  GLOBS
  private_constant(:GLOBS)

  def test_opens_a_skipped_folder_for_a_glob_that_spells_its_name
    assert_equal(%w[vendor/gem/lib/g.rb vendor/other/p.rb], ProjectTree.matched("vendor/**/*"))
    assert_equal(%w[tmp/t.rb], ProjectTree.matched("tmp/*"))
    assert_equal(%w[.git/config], ProjectTree.matched(".git/*"))
  end

  def test_skips_target_at_the_root_only_unless_the_glob_spells_it
    assert_equal(%w[crates/a/target/t.rs], ProjectTree.matched("**/*.rs"))
    assert_equal(%w[target/debug/gen.rs], ProjectTree.matched("target/**/*.rs"))
  end

  def test_opens_a_spelled_name_at_every_depth_the_glob_reaches_and_no_name_it_does_not_spell
    assert_equal(%w[node_modules/a/node_modules/q.js node_modules/m.js], ProjectTree.matched("node_modules/**/*.js"))
    assert_equal(%w[vendor/gem/lib/g.rb], ProjectTree.matched("vendor/gem/**/*"))
    assert_empty(ProjectTree.matched("vend*/**/*"))
  end

  def test_opens_a_skipped_folder_for_the_alternative_that_spells_it_only
    assert_equal(
      %w[lib/a.rb lib/deep/er/b.rb lib/tmp/t.rb lib/vendor/v.rb vendor/gem/lib/g.rb],
      ProjectTree.matched("{lib,vendor/gem}/**/*.rb")
    )
    assert_equal(%w[lib/a.rb vendor/other/p.rb], ProjectTree.matched("{lib/*.rb,vendor/other/*}"))
  end

  def test_passing_folders_by_changes_no_file_that_a_glob_matches
    every = Dir.glob("**/*", File::FNM_DOTMATCH, base: ProjectTree::ROOT)
    files = every.select { |path| File.lstat(File.join(ProjectTree::ROOT, path)).file? }
    files.sort!

    GLOBS.each do |text|
      assert_equal(Alibi::Glob.new(text).alternatives.select(files), ProjectTree.matched(text), text)
    end
  end

  def test_lists_nothing_of_a_folder_that_the_glob_cannot_reach
    assert_equal(%w[.hidden README lib/a.rb], Alibi::Project.new(ProjectTree::ROOT).paths(Alibi::Glob.new("lib/*").alternatives))
  end
end
