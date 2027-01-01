# frozen_string_literal: true

require "alibi_samples"
require "memory_project"
require "test_helper"

# Each of the project's own alibi files in .config/alibi/, and each example in examples/alibi/, finds every form of
# what it bans, and nothing else. AlibiSamples says where the samples are and how they are written. A new alibi file
# there needs a folder of samples too, or these tests fail.
class AlibiFilesTest < Minitest::Test
  def test_each_alibi_file_has_samples
    AlibiSamples::FOLDERS.each do |alibi_folder, fixtures|
      assert_empty(AlibiSamples.orphans(alibi_folder, fixtures), "samples that no alibi file in #{alibi_folder} has")
      AlibiSamples.for_folder(alibi_folder, fixtures).each { |samples| assert_path_exists(samples.folder) }
    end
  end

  def test_each_alibi_file_says_what_it_bans_and_why_in_at_least_three_lines
    AlibiSamples.all.each { |samples| assert_operator(samples.about.lines.size, :>=, 3, samples.name) }
  end

  def test_each_glob_matches_each_of_its_paths
    AlibiSamples.all.each do |samples|
      samples.paths.each do |path|
        assert_equal(1, samples.check(path, "x\n").files_checked, "#{samples.name}: #{path}")
      end
    end
  end

  # The project's globs name the folders they cover, since `**/` at the root would also reach what git leaves out,
  # such as build/dist/. A folder that no glob names is one that no alibi file checks. build/ is covered with no
  # folder below it, for the same reason.
  def test_each_glob_of_the_project_that_reaches_into_folders_names_every_folder_that_git_tracks
    paths = IO.popen(%w[git ls-files -z], &:read).split("\0")
    folders = Set.new(paths.grep(%r{/}) { |path| path[%r{\A[^/]+}] }).delete("build")
    recursive_globs.each do |name, glob|
      named = glob[%r{\{,build/,\{([^{}]+)\}/\*\*/\}}, 1].to_s.split(",")

      assert_equal(folders, Set.new(named), "#{name}: name each folder in the glob")
    end
  end

  def test_each_glob_skips_each_of_its_skipped_paths
    AlibiSamples.all.each do |samples|
      samples.skipped_paths.each do |path|
        project = MemoryProject.new([samples.paths.first, "x\n"], [path, "x\n"])

        assert_equal(1, samples.alibi_file.check(project).files_checked, "#{samples.name} reads #{path}")
      end
    end
  end

  def test_each_pattern_finds_exactly_one_match_in_each_form
    AlibiSamples.all.each do |samples|
      samples.forms.product(samples.paths).each do |form, path|
        found = samples.check(path, "#{form}\n").map(&:to_s)

        assert_equal(["#{path}:1: #{form.lines.first.chomp}"], found, "#{samples.name}: #{form}")
      end
    end
  end

  def test_each_pattern_finds_nothing_in_its_misses
    AlibiSamples.all.each do |samples|
      samples.misses.product(samples.paths).each do |text, path|
        assert_empty(samples.check(path, "#{text}\n").map(&:to_s), "#{samples.name}: #{text}")
      end
    end
  end

  private def recursive_globs
    globs = Dir.glob(".config/alibi/*.kdl").to_h do |path|
      [path, Alibi::AlibiFile.parse(File.binread(path)).values.text(:files).to_s]
    end
    globs.select { |_path, glob| glob.include?("**") }
  end
end
