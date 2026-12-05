# frozen_string_literal: true

module Alibi
  class Surroundings
    def initialize(folder:, projects:, asking:, examples: Examples.new)
      @folder = folder
      @projects = projects
      @asking = asking
      @examples = examples
      freeze
    end

    def alibi_files(request, err:)
      names = request.alibi_files { AlibiFolder.new(@folder).names }
      AlibiFiles.new(names, folder: @folder, err:)
    end

    def containing(folder)
      @projects.containing(folder)
    end

    def new_file(name)
      NewFile.new(name, folder: @folder)
    end

    def existing_file(name)
      ExistingFile.read(name, folder: @folder)
    end

    def project_of(name)
      # The folders above an alibi file that isn't written yet may not exist, and git knows only those that do.
      folder = File.dirname(File.absolute_path(name, @folder))
      folder = File.dirname(folder) until Dir.exist?(folder)
      containing(folder)
    end

    def example(name)
      @examples.named(name)
    end

    def answers(files, input:)
      @asking.answers(files, folder: @folder, input:)
    end
  end
end
