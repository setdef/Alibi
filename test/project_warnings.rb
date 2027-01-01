# frozen_string_literal: true

module ProjectWarnings
  ROOT = File.expand_path("..", __dir__)
  LEFT_OUT = [File.join(ROOT, "coverage", ""), File.join(ROOT, "tmp", ""), File.join(ROOT, "vendor", "")].freeze
  FILE_AND_LINE = /\A(?<path>.+?):\d+: warning: /
  private_constant(:ROOT, :LEFT_OUT, :FILE_AND_LINE)

  class Fault < StandardError; end

  def self.own?(message)
    path = FILE_AND_LINE.match(message)&.[](:path)
    return false unless path

    absolute = File.expand_path(path)
    absolute.start_with?(File.join(ROOT, "")) && LEFT_OUT.none? { |folder| absolute.start_with?(folder) }
  end

  module Hook
    def warn(message, ...)
      raise(Fault, message) if ProjectWarnings.own?(message)

      super
    end
  end
end

Warning.extend(ProjectWarnings::Hook)
