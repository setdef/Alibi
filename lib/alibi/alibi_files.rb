# frozen_string_literal: true

module Alibi
  class AlibiFiles
    none = [] #: Array[[String, AlibiFile]]
    NONE = none.freeze
    private_constant(:NONE)

    def initialize(names, folder:, err:)
      @names = names
      @folder = folder
      @err = err
      freeze
    end

    def size
      @names.size
    end

    def map(failure, &)
      @names.map { |name| attempt(name, failure, &) }
    end

    def read
      # A file that can't be read has had its error line written, and gives no pair.
      pairs = map(NONE) do |name, _path, file|
        [[name, file]] #: Array[[String, AlibiFile]]
      end
      ReadAlibiFiles.new(pairs.flat_map(&:itself), named: @names.size)
    end

    private def attempt(name, failure)
      path = NamedPath.new(name, folder: @folder)
      yield(name, path, AlibiFileReader.new(path.to_s, name).alibi_file)
    rescue Error, SystemCallError => e
      ErrorLine.new("#{name}: #{e.message}").write(@err)
      failure
    end
  end
end
