# frozen_string_literal: true

# Not RuboCop::RakeTask, which changes rake's working directory under the checks running beside it.
desc "Run RuboCop, every cop on, over the Ruby, the RBS, and the Ruby in the Markdown"
task :rubocop do
  sh("bundle", "exec", "rubocop")
end

namespace :reuse do
  desc "Fail when a file has no copyright and license that REUSE can read, in the file or in REUSE.toml"
  task :lint do
    sh("reuse", "lint")
  end
end
