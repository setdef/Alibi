# frozen_string_literal: true

module Alibi
  class Locating
    def initialize(folder:, project:)
      @folder = folder
      @project = project
      freeze
    end

    def alibi_files(request, err:)
      names = request.alibi_files { AlibiFolder.new(@folder).names }
      AlibiFiles.new(names, folder: @folder, err:)
    end

    def new_file(name)
      NewFile.new(name, folder: @folder)
    end

    def existing_file(name)
      ExistingFile.read(name, folder: @folder)
    end

    def checked_alibi_file(name)
      CheckedAlibiFile.new(existing_file(name), @project, name)
    end

    def paths(glob)
      @project.paths(glob)
    end

    def file(path)
      @project.file(path)
    end
  end
end
