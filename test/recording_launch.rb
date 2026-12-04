# frozen_string_literal: true

# Stands in for starting a program, as Alibi::Launch does: records each list of words and the file its last word names
# as it was, lets a block play the editor on that file, and answers the status that was chosen.
class RecordingLaunch
  attr_reader :started, :seen

  def initialize(status: 0, &editing)
    @status = status
    @editing = editing
    @started = []
    @seen = []
  end

  def run(program, arguments)
    @started << [program, *arguments]
    path = arguments.last
    @seen << File.read(path)
    @editing&.call(path)
    @status
  end

  def program
    started.first.first
  end

  def path
    started.first.last
  end
end
