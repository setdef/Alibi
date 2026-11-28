# frozen_string_literal: true

namespace :usage do
  desc "Lint the command-line spec, alibi.usage.kdl: any warning fails, and flags are in sorted order"
  task :lint do
    sh("usage", "lint", "--warnings-as-errors", "--sorted", "alibi.usage.kdl")
  end
end
