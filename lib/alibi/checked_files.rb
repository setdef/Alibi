# frozen_string_literal: true

module Alibi
  class CheckedFiles
    def initialize(files, matches, alibis)
      @files = files
      @matches = matches
      # Each file some alibi is for is indexed once, to find every snippet its alibis
      # name, and then forgotten, so a file's index never outlasts the search of it.
      wanted = alibis.map(&:wanted).group_by(&:first)
      @checked = wanted.to_h { |path, pairs| [path, checked(path, pairs.map(&:last))] }
      freeze
    end

    def at(path)
      @checked[path]
    end

    private def checked(path, snippets)
      # A path the glob doesn't match is an empty file, where nothing occurs.
      file = @files.fetch(path) { ProjectFile.new(path, "") }
      CheckedFile.new(file.snippet_index.places_of(snippets), @matches.fetch(path, []))
    end
  end
end
