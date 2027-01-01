# frozen_string_literal: true

# A project whose files are held in memory, as Alibi::Project holds those of a folder. It counts the checks, each of which
# asks it for its paths once.
class MemoryProject
  attr_reader(:checks)

  def initialize(*files)
    @files = files.to_h
    @checks = 0
  end

  def paths(_glob)
    @checks += 1
    @files.keys
  end

  def file(path)
    Alibi::ProjectFile.new(path, @files[path])
  end
end
