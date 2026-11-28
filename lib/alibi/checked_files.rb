# frozen_string_literal: true

module Alibi
  class CheckedFiles
    def initialize(files, matches, alibis)
      # Each file some alibi is for is indexed once, to find every snippet its alibis
      # name, and then forgotten, so a file's tables never outlast the search of it.
      wanted = Hash.new { |hash, path| hash[path] = [] } #: Hash[String, Array[Array[String]]]
      alibis.each { |alibi| alibi.wants { |path, snippet| wanted[path] << snippet.lines } }
      @checked = wanted.to_h { |path, runs| [path, checked(files, matches, path, runs)] }
      freeze
    end

    def at(path)
      @checked.fetch(path)
    end

    private def checked(files, matches, path, runs)
      # A path the glob doesn't match is an empty file, where nothing occurs.
      file = files.fetch(path) { ProjectFile.new(path, "") }
      CheckedFile.new(file.snippet_index.places_of(runs), matches.fetch(path, []))
    end
  end
end
