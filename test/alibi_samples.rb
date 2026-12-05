# frozen_string_literal: true

require "memory_project"

# The samples for one alibi file, kept in a folder named for it, in text files that no alibi file's glob matches, so
# the project's own check never reads them:
#
# - path.txt, a path on each line that the glob has to match;
# - matches.txt, forms the pattern has to find, each separated from the next by a blank line, since a form can span
#   lines;
# - misses.txt, text the pattern has to leave alone, in groups separated by blank lines;
# - skipped_paths.txt, optionally, a path on each line that the glob has to skip.
#
# A folder of alibi files has a folder of samples: .config/alibi/ has test/fixtures/alibi/, and examples/alibi/ has
# test/fixtures/example_alibi/.
class AlibiSamples
  FOLDERS = {
    File.expand_path("../.config/alibi", __dir__) => File.expand_path("fixtures/alibi", __dir__),
    File.expand_path("../examples/alibi", __dir__) => File.expand_path("fixtures/example_alibi", __dir__),
  }.freeze
  public_constant(:FOLDERS)

  # Every alibi file's samples, for each folder of alibi files.
  def self.all
    FOLDERS.flat_map { |alibi_folder, fixtures| for_folder(alibi_folder, fixtures) }
  end

  def self.for_folder(alibi_folder, fixtures)
    Dir.glob("*.kdl", base: alibi_folder).map { new(File.basename(it, ".kdl"), alibi_folder, fixtures) }
  end

  # The folders of samples that no alibi file in the folder is named for.
  def self.orphans(alibi_folder, fixtures)
    Dir.children(fixtures) - for_folder(alibi_folder, fixtures).map(&:name)
  end

  attr_reader(:name)

  def initialize(name, alibi_folder, fixtures)
    @name = name
    @alibi_folder = alibi_folder
    @fixtures = fixtures
  end

  def folder
    File.join(@fixtures, @name)
  end

  def source
    File.binread(File.join(@alibi_folder, "#{@name}.kdl"))
  end

  # What the alibi file says it bans, and why: its `about`, or, for an example, which is written by hand, the comment
  # that opens it.
  def about
    example? ? example.about : alibi_file_in_format_one.values.text(:about)
  end

  # The alibi file without its alibis. An alibi excuses a match in one of the project's own files, which a sample's
  # project doesn't hold, so with its alibis the alibi file would fail each sample as holding stale alibis.
  def alibi_file
    @alibi_file ||= Alibi::AlibiFile.new(glob: Alibi::Glob.new(glob), pattern: Alibi::Pattern.new(pattern))
  end

  def paths
    lines("path.txt")
  end

  def skipped_paths
    File.exist?(File.join(folder, "skipped_paths.txt")) ? lines("skipped_paths.txt") : []
  end

  def forms
    groups("matches.txt")
  end

  def misses
    groups("misses.txt")
  end

  # The verdict on a project that holds one file at path, with the given text.
  def check(path, text)
    alibi_file.check(MemoryProject.new([path, text]))
  end

  private def glob
    example? ? example.glob : alibi_file_in_format_one.values.text(:files).to_s
  end

  private def pattern
    example? ? example.pattern : alibi_file_in_format_one.values.text(:pattern).to_s
  end

  # An example is written by hand, as the source that alibi init --example reads, and each of the project's own alibi
  # files is in format 1.
  private def example?
    !source.match?(/^format 1$/)
  end

  private def example
    @example ||= Alibi::Example.new(@name, source)
  end

  private def alibi_file_in_format_one
    @alibi_file_in_format_one ||= Alibi::AlibiFile.parse(source)
  end

  private def lines(file)
    File.readlines(File.join(folder, file), chomp: true).reject(&:empty?)
  end

  private def groups(file)
    File.read(File.join(folder, file)).chomp.split(/\n{2,}/)
  end
end
