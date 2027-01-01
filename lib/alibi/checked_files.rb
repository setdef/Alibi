# frozen_string_literal: true

module Alibi
  class CheckedFiles
    def initialize(files, matches, alibis)
      @files = files
      @matches = matches
      wanted = alibis.map(&:wanted).group_by(&:first)
      @checked = wanted.to_h { |path, pairs| [path, checked(path, pairs.map(&:last))] }
      freeze
    end

    def at(path)
      @checked[path]
    end

    private def checked(path, snippets)
      file = @files.fetch(path) { ProjectFile.new(path, "") }
      CheckedFile.new(file.snippet_index.places_of(snippets), @matches.fetch(path, []))
    end
  end
end
