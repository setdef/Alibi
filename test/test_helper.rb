# frozen_string_literal: true

# First, so that it sees the warnings of everything that loads after it.
require_relative("project_warnings")

# SimpleCov starts before anything from lib loads, so it sees every line.
require "simplecov"

SimpleCov.start do
  deprecations(:raise)
  cover("lib/**/*.rb")
  cover("tasks/**/*.rb")
  enable_coverage(:branch)
  minimum_coverage(line: 100, branch: 100)
  coverage(:line) { minimum(100, per: :file) }
  coverage(:branch) { minimum(100, per: :file) }
  # Merging would count lines that only an earlier run, under another name, covered.
  merging(false)
  refuse_coverage_drop
end

require "minitest/autorun"

$LOAD_PATH.unshift(File.expand_path("../lib", __dir__))
require "alibi"
