# frozen_string_literal: true

module Alibi
  class Listing
    def initialize(files, ids:, out:, err:)
      @files = files
      @ids = ids
      @out = out
      @err = err
      freeze
    end

    def run
      read = @files.read
      faults = write(selections(read))
      (read.complete? && faults.empty?) ? ExitStatus::PASSED : ExitStatus::ERRORED
    end

    private def selections(read)
      read.map { |name, file| [name, IdSelection.new(file, @ids)] } #: Array[[String, IdSelection]]
    end

    private def write(selections)
      AlibiList.new(selections).write(@out)
      faults = selections.flat_map { |name, selection| selection.faults(name) }
      ErrorLines.new(faults).write(@err)
      faults
    end
  end
end
