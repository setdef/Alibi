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
      refuse_outside(name)
      NewFile.new(name, folder: @folder)
    end

    def existing_file(name)
      ExistingFile.read(name, folder: @folder)
    end

    def checked_alibi_file(name)
      refuse_outside(name)
      CheckedAlibiFile.new(existing_file(name), @project, name)
    end

    def refuse_outside(name)
      NamedPath.new(name, folder: @folder).refuse_outside
    rescue Error => e
      # As a check names the alibi file in an error about it.
      raise(Error, "#{name}: #{e.message}")
    end

    def paths(glob)
      @project.paths(glob)
    end

    def file(path)
      @project.file(path)
    end
  end
end
