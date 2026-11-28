# frozen_string_literal: true

require_relative("usage_references")

namespace :usage do
  desc "Lint the command-line spec, alibi.usage.kdl: any warning fails, and flags are in sorted order"
  task :lint do
    sh("usage", "lint", "--warnings-as-errors", "--sorted", "alibi.usage.kdl")
  end

  desc "Fail when the command-line reference differs from what the command-line spec generates"
  task :references do
    next puts("The command-line reference matches the command-line spec.") unless UsageReferences.new(".").stale?

    abort(<<~MESSAGE)
      docs/reference/cli.md is out of date. Never edit it by hand. Generate it again from alibi.usage.kdl:
        #{UsageReferences.regenerate_command}
    MESSAGE
  end
end
