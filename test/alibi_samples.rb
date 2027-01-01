# frozen_string_literal: true

require "memory_project"

module Alibi
  class AlibiSamples
    FOLDERS = {
      File.expand_path("../.config/alibi", __dir__) => File.expand_path("fixtures/alibi", __dir__),
      File.expand_path("../examples/alibi", __dir__) => File.expand_path("fixtures/example_alibi", __dir__),
    }.freeze
    public_constant(:FOLDERS)

    def self.all
      FOLDERS.flat_map { |alibi_folder, fixtures| for_folder(alibi_folder, fixtures) }
    end

    def self.for_folder(alibi_folder, fixtures)
      Dir.glob("*.kdl", base: alibi_folder).map { new(File.basename(it, ".kdl"), alibi_folder, fixtures) }
    end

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

    def about
      example? ? example.about : alibi_file_in_format_one.values.text(:about)
    end

    def alibi_file
      # Without the file's alibis: they excuse the project's code, so in a sample each would be stale.
      @alibi_file ||= AlibiFile.new(glob: Glob.new(glob), pattern: Pattern.new(pattern))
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

    def check(path, text)
      alibi_file.check(MemoryProject.new([path, text]))
    end

    private def glob
      example? ? example.glob : alibi_file_in_format_one.values.text(:files).to_s
    end

    private def pattern
      example? ? example.pattern : alibi_file_in_format_one.values.text(:pattern).to_s
    end

    private def example?
      !source.match?(/^format 1$/)
    end

    private def example
      @example ||= Example.new(@name, source)
    end

    private def alibi_file_in_format_one
      @alibi_file_in_format_one ||= AlibiFile.parse(source)
    end

    private def lines(file)
      File.readlines(File.join(folder, file), chomp: true).reject(&:empty?)
    end

    private def groups(file)
      File.read(File.join(folder, file)).chomp.split(/\n{2,}/)
    end
  end
end
