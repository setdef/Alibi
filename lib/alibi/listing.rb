# frozen_string_literal: true

module Alibi
  class Listing
    def initialize(files, out:)
      @files = files
      @out = out
      freeze
    end

    def run
      read = @files.read
      AlibiList.new(read).write(@out)
      read.complete? ? ExitStatus::PASSED : ExitStatus::ERRORED
    end
  end
end
