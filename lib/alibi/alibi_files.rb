# frozen_string_literal: true

module Alibi
  class AlibiFiles
    def initialize(names, folder:, err:)
      @names = names
      @folder = folder
      @err = err
      freeze
    end

    def map(failure, &)
      @names.map { |name| attempt(name, failure, &) }
    end

    private def attempt(name, failure)
      path = File.expand_path(name, @folder)
      yield(name, path, AlibiFileReader.new(path).alibi_file)
    rescue Error, SystemCallError => e
      ErrorLine.new("#{name}: #{e.message}").write(@err)
      failure
    end
  end
end
