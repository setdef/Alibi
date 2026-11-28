# frozen_string_literal: true

module Alibi
  class CheckedFiles
    def initialize(files, matches, alibis)
      @files = files
      @matches = matches
      # Each file some alibi is for is indexed once, to find every snippet its alibis
      # name, and then forgotten, so a file's index never outlasts the search of it.
      @checked = wanted(alibis).to_h { |path, snippets| [path, checked(path, snippets)] }
      freeze
    end

    def at(path)
      @checked[path]
    end

    private def wanted(alibis)
      wanting = alibis.map(&:wanted).group_by(&:first)
      wanting.transform_values { |pairs| pairs.map(&:last) }
    end

    private def checked(path, snippets)
      # A path the glob doesn't match is an empty file, where nothing occurs.
      file = @files.fetch(path) { ProjectFile.new(path, "") }
      CheckedFile.new(file.snippet_index.places_of(snippets), @matches.fetch(path, []))
    end
  end
end
