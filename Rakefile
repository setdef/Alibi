# frozen_string_literal: true

Dir.glob("tasks/**/*.rake").each { |path| import(path) }

desc "Run every check of the gate at once"
multitask default: %w[
  bundle:frozen
  test
  rubocop
  rubycritic
  steep
  reuse:lint
  rdoc:coverage
  docs:placement
  docs:site
  usage:lint
  usage:references
  actionlint
  shellcheck
  alibi
]
