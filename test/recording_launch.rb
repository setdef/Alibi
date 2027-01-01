# frozen_string_literal: true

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
