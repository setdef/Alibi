# frozen_string_literal: true

module Alibi
  class Unreadable < Error
    def initialize(path, error, root:)
      relative = path.delete_prefix(File.join(root, ""))
      name = (relative == path) ? "the folder where Alibi runs" : "#{relative}, which the glob reaches"
      super("can't read #{name}: #{SystemReason.new(error)}")
    end
  end
end
